package com.uniticket.dao;

import com.uniticket.model.Ticket;
import com.uniticket.util.DBConnection;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

public class TicketDAO {

    private static final String SELECT =
        "SELECT t.*, m.description AS menu_desc, CONCAT(u.prenom,' ',u.nom) AS etu_nom "
      + "FROM ticket t JOIN menu m ON t.menu_id=m.id JOIN utilisateur u ON t.etudiant_id=u.id ";

    /** Réserve un ticket : vérifie quota et solde, débite le solde (transaction). */
    public String reserver(int etudiantId, int menuId) throws SQLException {
        try (Connection c = DBConnection.getConnection()) {
            c.setAutoCommit(false);
            try {
                double prix; int quota;
                try (PreparedStatement ps = c.prepareStatement("SELECT prix, quota FROM menu WHERE id=? FOR UPDATE")) {
                    ps.setInt(1, menuId);
                    ResultSet rs = ps.executeQuery();
                    if (!rs.next()) throw new SQLException("Menu introuvable");
                    prix = rs.getDouble("prix");
                    quota = rs.getInt("quota");
                }
                int pris;
                try (PreparedStatement ps = c.prepareStatement("SELECT COUNT(*) FROM ticket WHERE menu_id=? AND statut<>'ANNULE'")) {
                    ps.setInt(1, menuId);
                    ResultSet rs = ps.executeQuery();
                    rs.next();
                    pris = rs.getInt(1);
                }
                if (pris >= quota) throw new SQLException("Quota atteint pour ce menu");

                double solde;
                try (PreparedStatement ps = c.prepareStatement("SELECT solde FROM utilisateur WHERE id=? FOR UPDATE")) {
                    ps.setInt(1, etudiantId);
                    ResultSet rs = ps.executeQuery();
                    rs.next();
                    solde = rs.getDouble("solde");
                }
                if (solde < prix) throw new SQLException("Solde insuffisant");

                try (PreparedStatement ps = c.prepareStatement("UPDATE utilisateur SET solde = solde - ? WHERE id=?")) {
                    ps.setDouble(1, prix);
                    ps.setInt(2, etudiantId);
                    ps.executeUpdate();
                }
                String code = "TK" + UUID.randomUUID().toString().substring(0, 8).toUpperCase();
                try (PreparedStatement ps = c.prepareStatement("INSERT INTO ticket (code, etudiant_id, menu_id) VALUES (?,?,?)")) {
                    ps.setString(1, code);
                    ps.setInt(2, etudiantId);
                    ps.setInt(3, menuId);
                    ps.executeUpdate();
                }
                c.commit();
                return code;
            } catch (SQLException e) {
                c.rollback();
                throw e;
            }
        }
    }

    public List<Ticket> listerParEtudiant(int etudiantId) throws SQLException {
        List<Ticket> l = new ArrayList<>();
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(SELECT + "WHERE t.etudiant_id=? ORDER BY t.date_reservation DESC")) {
            ps.setInt(1, etudiantId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) l.add(map(rs));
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

    /** Valide un ticket par son code (uniquement le jour de la réservation). Retourne true si validé. */
    public boolean valider(String code) throws SQLException {
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(
                 "UPDATE ticket SET statut='VALIDE' WHERE code=? AND statut='RESERVE' "
               + "AND DATE(date_reservation)=CURDATE()")) {
            ps.setString(1, code);
            return ps.executeUpdate() > 0;
        }
    }

    /** Annule un ticket RESERVE et rembourse l'étudiant (transaction). true si annulé. */
    public boolean annuler(String code) throws SQLException {
        try (Connection c = DBConnection.getConnection()) {
            c.setAutoCommit(false);
            try {
                int etudiantId;
                double prix;
                try (PreparedStatement ps = c.prepareStatement(
                        "SELECT t.etudiant_id, m.prix FROM ticket t JOIN menu m ON t.menu_id=m.id "
                      + "WHERE t.code=? AND t.statut='RESERVE' FOR UPDATE")) {
                    ps.setString(1, code);
                    ResultSet rs = ps.executeQuery();
                    if (!rs.next()) { c.rollback(); return false; }
                    etudiantId = rs.getInt("etudiant_id");
                    prix = rs.getDouble("prix");
                }
                try (PreparedStatement ps = c.prepareStatement("UPDATE ticket SET statut='ANNULE' WHERE code=?")) {
                    ps.setString(1, code);
                    ps.executeUpdate();
                }
                try (PreparedStatement ps = c.prepareStatement("UPDATE utilisateur SET solde = solde + ? WHERE id=?")) {
                    ps.setDouble(1, prix);
                    ps.setInt(2, etudiantId);
                    ps.executeUpdate();
                }
                c.commit();
                return true;
            } catch (SQLException e) {
                c.rollback();
                throw e;
            }
        }
    }

    /** Annule (et rembourse) tous les tickets RESERVE dont le jour de réservation est dépassé. */
    public int annulerExpires() throws SQLException {
        List<String> codes = new ArrayList<>();
        try (Connection c = DBConnection.getConnection();
             Statement st = c.createStatement();
             ResultSet rs = st.executeQuery(
                 "SELECT code FROM ticket WHERE statut='RESERVE' AND date_reservation < CURDATE()")) {
            while (rs.next()) codes.add(rs.getString(1));
        }
        int n = 0;
        for (String code : codes) if (annuler(code)) n++;
        return n;
    }

    /** Retourne le ticket correspondant au code, ou null s'il n'existe pas. */
    public Ticket trouverParCode(String code) throws SQLException {
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(SELECT + "WHERE t.code=?")) {
            ps.setString(1, code);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return map(rs);
        }
        return null;
    }

    /** Liste les tickets d'un statut donné (les plus anciens d'abord). */
    public List<Ticket> listerParStatut(String statut) throws SQLException {
        List<Ticket> l = new ArrayList<>();
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(SELECT + "WHERE t.statut=? ORDER BY t.date_reservation ASC")) {
            ps.setString(1, statut);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) l.add(map(rs));
        }
        return l;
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
        return t;
    }
}