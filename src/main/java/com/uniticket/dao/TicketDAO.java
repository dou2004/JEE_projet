package com.uniticket.dao;

import com.uniticket.model.ScanResult;
import com.uniticket.model.Ticket;
import com.uniticket.util.DBConnection;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.security.SecureRandom;
import java.sql.*;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.List;

/**
 * Tickets de repas.
 * Règle : la réservation ne débite JAMAIS le compte. Le débit a lieu uniquement au scan par un agent,
 * dans une transaction unique (verrou sur le ticket puis sur l'étudiant, toujours dans cet ordre).
 */
public class TicketDAO {

    private static final String SELECT =
        "SELECT t.*, m.description AS menu_desc, m.date_menu AS menu_date, m.type_repas AS menu_type, m.prix AS menu_prix, "
      + "CONCAT(u.prenom,' ',u.nom) AS etu_nom "
      + "FROM ticket t JOIN menu m ON t.menu_id=m.id JOIN utilisateur u ON t.etudiant_id=u.id ";

    private static final SecureRandom RNG = new SecureRandom();
    /** Alphabet sans caractères ambigus (0/O, 1/I). Compatible avec la regex ^TK[A-Z0-9]{8}$ de valider.jsp. */
    private static final String ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";

    // ------------------------------------------------------------------ Réservation (aucun débit)

    /** Réserve un repas : vérifie la date et le quota. Aucun débit, aucune vérification de solde. */
    public String reserver(int etudiantId, int menuId) throws SQLException {
        try (Connection c = DBConnection.getConnection()) {
            c.setAutoCommit(false);
            try {
                int quota;
                try (PreparedStatement ps = c.prepareStatement(
                        "SELECT quota, (date_menu >= CURDATE()) AS futur FROM menu WHERE id=? FOR UPDATE")) {
                    ps.setInt(1, menuId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) throw new SQLException("Menu introuvable");
                        if (!rs.getBoolean("futur")) throw new SQLException("Ce menu n'est plus disponible : sa date est passée.");
                        quota = rs.getInt("quota");
                    }
                }
                int pris;
                try (PreparedStatement ps = c.prepareStatement(
                        "SELECT COUNT(*) FROM ticket WHERE menu_id=? AND statut NOT IN ('ANNULE','EXPIRE')")) {
                    ps.setInt(1, menuId);
                    try (ResultSet rs = ps.executeQuery()) { rs.next(); pris = rs.getInt(1); }
                }
                if (pris >= quota) throw new SQLException("Quota atteint pour ce menu");

                String code = nouveauCode(c);
                int ticketId = 0;
                try (PreparedStatement ps = c.prepareStatement(
                        "INSERT INTO ticket (code, etudiant_id, menu_id) VALUES (?,?,?)", Statement.RETURN_GENERATED_KEYS)) {
                    ps.setString(1, code);
                    ps.setInt(2, etudiantId);
                    ps.setInt(3, menuId);
                    ps.executeUpdate();
                    try (ResultSet k = ps.getGeneratedKeys()) { if (k.next()) ticketId = k.getInt(1); }
                }
                journal(c, etudiantId, "RESERVATION", ticketId, "menu=" + menuId);
                c.commit();
                return code;
            } catch (SQLException | RuntimeException e) {
                c.rollback();
                throw e;
            }
        }
    }

    // ------------------------------------------------------------------ Scan au restaurant (le débit a lieu ici)

    /**
     * Scanne un ticket. agentId = utilisateur connecté (son rôle est revérifié en base).
     * Tout se passe dans une transaction : ticket verrouillé (FOR UPDATE), puis étudiant verrouillé.
     */
    public ScanResult scanner(String code, Integer agentId) throws SQLException {
        try (Connection c = DBConnection.getConnection()) {
            c.setAutoCommit(false);
            try {
                ScanResult r = scannerTx(c, code, agentId);
                c.commit(); // valide aussi les écritures d'historique des refus
                return r;
            } catch (SQLException | RuntimeException e) {
                c.rollback();
                throw e;
            }
        }
    }

    private ScanResult scannerTx(Connection c, String code, Integer agentId) throws SQLException {
        if (agentId != null && !estPersonnel(c, agentId)) {
            journal(c, agentId, "SCAN_NON_AUTORISE", null, null);
            return ScanResult.of(ScanResult.Statut.NON_AUTORISE, "Action réservée au personnel du restaurant.");
        }
        if (code == null || code.isEmpty()) {
            return ScanResult.of(ScanResult.Statut.INTROUVABLE, "Aucun ticket ne correspond à ce code.");
        }

        int ticketId, etudiantId, menuId;
        String statut;
        boolean paye;
        try (PreparedStatement ps = c.prepareStatement(
                "SELECT id, etudiant_id, menu_id, statut, paye_a_la_reservation FROM ticket WHERE code=? FOR UPDATE")) {
            ps.setString(1, code);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) {
                    journal(c, agentId, "SCAN_INCONNU", null, "code=" + tronquer(code, 20));
                    return ScanResult.of(ScanResult.Statut.INTROUVABLE, "Aucun ticket ne correspond à ce code.");
                }
                ticketId = rs.getInt("id");
                etudiantId = rs.getInt("etudiant_id");
                menuId = rs.getInt("menu_id");
                statut = rs.getString("statut");
                paye = rs.getBoolean("paye_a_la_reservation");
            }
        }

        BigDecimal prix; String desc, nom; int jours; Date dateMenu;
        try (PreparedStatement ps = c.prepareStatement(
                "SELECT m.prix, m.description, m.date_menu, DATEDIFF(m.date_menu, CURDATE()) AS jours, "
              + "CONCAT(u.prenom,' ',u.nom) AS nom FROM menu m, utilisateur u WHERE m.id=? AND u.id=?")) {
            ps.setInt(1, menuId);
            ps.setInt(2, etudiantId);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) throw new SQLException("Données du ticket incohérentes");
                prix = rs.getBigDecimal("prix");
                desc = rs.getString("description");
                dateMenu = rs.getDate("date_menu");
                jours = rs.getInt("jours");
                nom = rs.getString("nom");
            }
        }

        ScanResult r = new ScanResult();
        r.setCode(code);
        r.setEtudiantNom(nom);
        r.setMenuDescription(desc);
        r.setMontant(prix);

        if (!"RESERVE".equals(statut)) {
            ScanResult.Statut s;
            String msg;
            switch (statut == null ? "" : statut) {
                case "VALIDE": s = ScanResult.Statut.DEJA_UTILISE; msg = "Ce ticket a déjà été utilisé."; break;
                case "ANNULE": s = ScanResult.Statut.ANNULE;       msg = "Ce ticket a été annulé."; break;
                case "EXPIRE": s = ScanResult.Statut.EXPIRE;       msg = "Ce ticket a expiré."; break;
                default:       s = ScanResult.Statut.INVALIDE;     msg = "Ce ticket n'est pas valide."; break;
            }
            journal(c, agentId, "SCAN_REFUSE", ticketId, "statut=" + statut);
            r.setStatut(s); r.setMessage(msg);
            return r;
        }

        if (jours < 0) { // date de retrait dépassée : on expire le ticket (remboursé seulement s'il avait été payé à la réservation)
            cloturerSansRetrait(c, ticketId, etudiantId, paye, prix, "EXPIRE", agentId, "EXPIRATION");
            r.setStatut(ScanResult.Statut.EXPIRE);
            r.setMessage("Ce ticket a expiré : sa date de retrait est dépassée.");
            return r;
        }
        if (jours > 0) {
            journal(c, agentId, "SCAN_REFUSE", ticketId, "pas_encore_valable");
            r.setStatut(ScanResult.Statut.PAS_ENCORE_VALABLE);
            r.setMessage("Ce ticket n'est valable que le " + new SimpleDateFormat("dd/MM/yyyy").format(dateMenu) + ".");
            return r;
        }

        // ---- Jour de retrait : paiement
        if (paye) { // ancien ticket déjà débité à la réservation : aucun nouveau débit
            marquerUtilise(c, ticketId, agentId);
            journal(c, agentId, "SCAN_OK", ticketId, "deja_paye");
            r.setStatut(ScanResult.Statut.OK);
            r.setMessage("Ticket validé (déjà payé à la réservation).");
            return r;
        }

        BigDecimal solde = verrouillerSolde(c, etudiantId);
        if (solde.compareTo(prix) < 0) {
            BigDecimal manquant = prix.subtract(solde);
            journal(c, agentId, "SCAN_SOLDE_INSUFFISANT", ticketId, "manquant=" + manquant.toPlainString());
            r.setStatut(ScanResult.Statut.SOLDE_INSUFFISANT);
            r.setManquant(manquant);
            r.setMessage("Solde insuffisant : il manque " + dt(manquant)
                + ". Le ticket reste valable : l'étudiant peut recharger son compte puis le présenter à nouveau.");
            return r;
        }

        try (PreparedStatement ps = c.prepareStatement(
                "UPDATE utilisateur SET solde = solde - ? WHERE id=? AND solde >= ?")) {
            ps.setBigDecimal(1, prix);
            ps.setInt(2, etudiantId);
            ps.setBigDecimal(3, prix);
            if (ps.executeUpdate() != 1) throw new SQLException("Débit refusé : solde modifié entre-temps");
        }
        transaction(c, etudiantId, "PAIEMENT_REPAS", prix, solde, solde.subtract(prix), ticketId);
        marquerUtilise(c, ticketId, agentId);
        journal(c, agentId, "SCAN_OK", ticketId, "debit=" + prix.toPlainString());
        r.setStatut(ScanResult.Statut.OK);
        r.setMessage("Paiement confirmé : " + dt(prix) + " débités.");
        return r;
    }

    /** Ancienne API : valide un ticket sans identifier l'agent (l'appelant doit avoir vérifié le rôle). */
    @Deprecated
    public boolean valider(String code) throws SQLException {
        return scanner(code, null).isOk();
    }

    // ------------------------------------------------------------------ Annulation et expiration

    public boolean annuler(String code) throws SQLException { return annuler(code, null); }

    /** Annule un ticket RESERVE. Rembourse uniquement s'il avait été débité à la réservation (ancienne règle). */
    public boolean annuler(String code, Integer acteurId) throws SQLException {
        try (Connection c = DBConnection.getConnection()) {
            c.setAutoCommit(false);
            try {
                int ticketId, etudiantId, menuId; boolean paye;
                try (PreparedStatement ps = c.prepareStatement(
                        "SELECT id, etudiant_id, menu_id, paye_a_la_reservation FROM ticket WHERE code=? AND statut='RESERVE' FOR UPDATE")) {
                    ps.setString(1, code);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) { c.rollback(); return false; }
                        ticketId = rs.getInt("id"); etudiantId = rs.getInt("etudiant_id");
                        menuId = rs.getInt("menu_id"); paye = rs.getBoolean("paye_a_la_reservation");
                    }
                }
                cloturerSansRetrait(c, ticketId, etudiantId, paye, prixDuMenu(c, menuId), "ANNULE", acteurId, "ANNULATION");
                c.commit();
                return true;
            } catch (SQLException | RuntimeException e) {
                c.rollback();
                throw e;
            }
        }
    }

    /** Expire tous les tickets RESERVE dont la date de retrait est dépassée. Aucun débit. Retourne le nombre de tickets expirés. */
    public int expirerTickets() throws SQLException {
        List<String> codes = new ArrayList<>();
        try (Connection c = DBConnection.getConnection();
             Statement st = c.createStatement();
             ResultSet rs = st.executeQuery(
                 "SELECT t.code FROM ticket t JOIN menu m ON t.menu_id=m.id "
               + "WHERE t.statut='RESERVE' AND m.date_menu < CURDATE()")) {
            while (rs.next()) codes.add(rs.getString(1));
        }
        int n = 0;
        for (String code : codes) if (expirer(code)) n++;
        return n;
    }

    /** @deprecated remplacée par {@link #expirerTickets()} ; conservée pour les appelants existants. */
    @Deprecated
    public int annulerExpires() throws SQLException { return expirerTickets(); }

    private boolean expirer(String code) throws SQLException {
        try (Connection c = DBConnection.getConnection()) {
            c.setAutoCommit(false);
            try {
                int ticketId, etudiantId, menuId; boolean paye;
                try (PreparedStatement ps = c.prepareStatement(
                        "SELECT t.id, t.etudiant_id, t.menu_id, t.paye_a_la_reservation FROM ticket t JOIN menu m ON t.menu_id=m.id "
                      + "WHERE t.code=? AND t.statut='RESERVE' AND m.date_menu < CURDATE() FOR UPDATE")) {
                    ps.setString(1, code);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) { c.rollback(); return false; }
                        ticketId = rs.getInt("id"); etudiantId = rs.getInt("etudiant_id");
                        menuId = rs.getInt("menu_id"); paye = rs.getBoolean("paye_a_la_reservation");
                    }
                }
                cloturerSansRetrait(c, ticketId, etudiantId, paye, prixDuMenu(c, menuId), "EXPIRE", null, "EXPIRATION");
                c.commit();
                return true;
            } catch (SQLException | RuntimeException e) {
                c.rollback();
                throw e;
            }
        }
    }

    // ------------------------------------------------------------------ Lectures

    public List<Ticket> listerParEtudiant(int etudiantId) throws SQLException {
        List<Ticket> l = new ArrayList<>();
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(SELECT + "WHERE t.etudiant_id=? ORDER BY t.date_reservation DESC")) {
            ps.setInt(1, etudiantId);
            try (ResultSet rs = ps.executeQuery()) { while (rs.next()) l.add(map(rs)); }
        }
        return l;
    }

    public List<Ticket> listerTous() throws SQLException {
        List<Ticket> l = new ArrayList<>();
        try (Connection c = DBConnection.getConnection();
             Statement st = c.createStatement();
             ResultSet rs = st.executeQuery(SELECT + "ORDER BY t.date_reservation DESC")) {
            while (rs.next()) l.add(map(rs));
        }
        return l;
    }

    public Ticket trouverParCode(String code) throws SQLException {
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(SELECT + "WHERE t.code=?")) {
            ps.setString(1, code);
            try (ResultSet rs = ps.executeQuery()) { if (rs.next()) return map(rs); }
        }
        return null;
    }

    public List<Ticket> listerParStatut(String statut) throws SQLException {
        List<Ticket> l = new ArrayList<>();
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(SELECT + "WHERE t.statut=? ORDER BY t.date_reservation ASC")) {
            ps.setString(1, statut);
            try (ResultSet rs = ps.executeQuery()) { while (rs.next()) l.add(map(rs)); }
        }
        return l;
    }

    /** Tickets en attente dont la date de retrait est aujourd'hui (liste du guichet). */
    public List<Ticket> listerAValiderAujourdhui() throws SQLException {
        List<Ticket> l = new ArrayList<>();
        try (Connection c = DBConnection.getConnection();
             Statement st = c.createStatement();
             ResultSet rs = st.executeQuery(SELECT + "WHERE t.statut='RESERVE' AND m.date_menu = CURDATE() ORDER BY t.date_reservation ASC")) {
            while (rs.next()) l.add(map(rs));
        }
        return l;
    }

    // ------------------------------------------------------------------ Outils internes

    /** Clôture un ticket RESERVE (ANNULE ou EXPIRE). Remboursement uniquement si débité à la réservation. */
    private void cloturerSansRetrait(Connection c, int ticketId, int etudiantId, boolean paye, BigDecimal prix,
                                     String nouveauStatut, Integer acteur, String action) throws SQLException {
        if (paye) {
            BigDecimal solde = verrouillerSolde(c, etudiantId);
            try (PreparedStatement ps = c.prepareStatement("UPDATE utilisateur SET solde = solde + ? WHERE id=?")) {
                ps.setBigDecimal(1, prix);
                ps.setInt(2, etudiantId);
                ps.executeUpdate();
            }
            transaction(c, etudiantId, "REMBOURSEMENT", prix, solde, solde.add(prix), ticketId);
        }
        try (PreparedStatement ps = c.prepareStatement("UPDATE ticket SET statut=? WHERE id=? AND statut='RESERVE'")) {
            ps.setString(1, nouveauStatut);
            ps.setInt(2, ticketId);
            if (ps.executeUpdate() != 1) throw new SQLException("Ticket déjà modifié");
        }
        journal(c, acteur, action, ticketId, paye ? "rembourse=" + prix.toPlainString() : "sans_debit");
    }

    private void marquerUtilise(Connection c, int ticketId, Integer agentId) throws SQLException {
        try (PreparedStatement ps = c.prepareStatement(
                "UPDATE ticket SET statut='VALIDE', date_retrait=NOW(), agent_id=? WHERE id=? AND statut='RESERVE'")) {
            if (agentId == null) ps.setNull(1, Types.INTEGER); else ps.setInt(1, agentId);
            ps.setInt(2, ticketId);
            if (ps.executeUpdate() != 1) throw new SQLException("Ticket déjà utilisé");
        }
    }

    private BigDecimal verrouillerSolde(Connection c, int etudiantId) throws SQLException {
        try (PreparedStatement ps = c.prepareStatement("SELECT solde FROM utilisateur WHERE id=? FOR UPDATE")) {
            ps.setInt(1, etudiantId);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) throw new SQLException("Étudiant introuvable");
                return rs.getBigDecimal("solde");
            }
        }
    }

    private BigDecimal prixDuMenu(Connection c, int menuId) throws SQLException {
        try (PreparedStatement ps = c.prepareStatement("SELECT prix FROM menu WHERE id=?")) {
            ps.setInt(1, menuId);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) throw new SQLException("Menu introuvable");
                return rs.getBigDecimal("prix");
            }
        }
    }

    private boolean estPersonnel(Connection c, int userId) throws SQLException {
        try (PreparedStatement ps = c.prepareStatement("SELECT role FROM utilisateur WHERE id=?")) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) return false;
                String role = rs.getString("role");
                return "AGENT".equals(role) || "RESPONSABLE".equals(role);
            }
        }
    }

    private void transaction(Connection c, int userId, String type, BigDecimal montant,
                             BigDecimal avant, BigDecimal apres, Integer ticketId) throws SQLException {
        try (PreparedStatement ps = c.prepareStatement(
                "INSERT INTO transaction_compte (utilisateur_id, type, montant, solde_avant, solde_apres, ticket_id) "
              + "VALUES (?,?,?,?,?,?)")) {
            ps.setInt(1, userId);
            ps.setString(2, type);
            ps.setBigDecimal(3, montant);
            ps.setBigDecimal(4, avant);
            ps.setBigDecimal(5, apres);
            if (ticketId == null) ps.setNull(6, Types.INTEGER); else ps.setInt(6, ticketId);
            ps.executeUpdate();
        }
    }

    private void journal(Connection c, Integer acteur, String action, Integer ticketId, String details) throws SQLException {
        try (PreparedStatement ps = c.prepareStatement(
                "INSERT INTO journal_operation (acteur_id, action, ticket_id, details) VALUES (?,?,?,?)")) {
            if (acteur == null) ps.setNull(1, Types.INTEGER); else ps.setInt(1, acteur);
            ps.setString(2, action);
            if (ticketId == null || ticketId == 0) ps.setNull(3, Types.INTEGER); else ps.setInt(3, ticketId);
            ps.setString(4, details);
            ps.executeUpdate();
        }
    }

    /** Code court (saisie manuelle) tiré d'un SecureRandom, unique en base. */
    private String nouveauCode(Connection c) throws SQLException {
        for (int essai = 0; essai < 10; essai++) {
            StringBuilder sb = new StringBuilder("TK");
            for (int i = 0; i < 8; i++) sb.append(ALPHABET.charAt(RNG.nextInt(ALPHABET.length())));
            String code = sb.toString();
            try (PreparedStatement ps = c.prepareStatement("SELECT 1 FROM ticket WHERE code=?")) {
                ps.setString(1, code);
                try (ResultSet rs = ps.executeQuery()) { if (!rs.next()) return code; }
            }
        }
        throw new SQLException("Impossible de générer un code unique");
    }

    private static String tronquer(String s, int max) { return s.length() <= max ? s : s.substring(0, max); }

    private static String dt(BigDecimal v) {
        return v.setScale(3, RoundingMode.HALF_UP).toPlainString().replace('.', ',') + " DT";
    }

    private Ticket map(ResultSet rs) throws SQLException {
        Ticket t = new Ticket();
        t.setId(rs.getInt("id"));
        t.setCode(rs.getString("code"));
        t.setEtudiantId(rs.getInt("etudiant_id"));
        t.setMenuId(rs.getInt("menu_id"));
        t.setDateReservation(rs.getTimestamp("date_reservation"));
        t.setStatut(rs.getString("statut"));
        t.setMenuDescription(rs.getString("menu_desc"));
        t.setEtudiantNom(rs.getString("etu_nom"));
        t.setDateMenu(rs.getDate("menu_date"));
        t.setTypeRepas(rs.getString("menu_type"));
        t.setMenuPrix(rs.getBigDecimal("menu_prix"));
        t.setDateRetrait(rs.getTimestamp("date_retrait"));
        return t;
    }
}