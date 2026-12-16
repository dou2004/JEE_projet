package com.uniticket.dao;

import com.uniticket.model.Recharge;
import com.uniticket.util.DBConnection;
import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * Recharges du compte.
 * RÈGLE ABSOLUE : le solde n'est crédité que par {@link #confirmerD17}, pour une recharge D17 EN_ATTENTE,
 * après vérification de la confirmation du fournisseur. Une recharge SIMULEE ne crédite jamais le compte.
 */
public class RechargeDAO {

    /** Enregistre une recharge simulée (aucun paiement réel, aucun crédit). Retourne son id. */
    public long creerSimulation(int utilisateurId, BigDecimal montant) throws SQLException {
        return inserer(utilisateurId, montant, "SIMULATION", "SIMULEE");
    }

    /** Enregistre une demande de recharge D17 en attente de confirmation. Retourne son id. */
    public long creerDemandeD17(int utilisateurId, BigDecimal montant) throws SQLException {
        return inserer(utilisateurId, montant, "D17", "EN_ATTENTE");
    }

    private long inserer(int utilisateurId, BigDecimal montant, String fournisseur, String statut) throws SQLException {
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(
                 "INSERT INTO recharge (utilisateur_id, montant, fournisseur, statut) VALUES (?,?,?,?)",
                 Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, utilisateurId);
            ps.setBigDecimal(2, montant);
            ps.setString(3, fournisseur);
            ps.setString(4, statut);
            ps.executeUpdate();
            try (ResultSet k = ps.getGeneratedKeys()) { return k.next() ? k.getLong(1) : 0; }
        }
    }

    public List<Recharge> listerParUtilisateur(int utilisateurId, int limite) throws SQLException {
        List<Recharge> l = new ArrayList<>();
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(
                 "SELECT id, utilisateur_id, montant, fournisseur, statut, reference_fournisseur, date_creation, date_confirmation "
               + "FROM recharge WHERE utilisateur_id=? ORDER BY date_creation DESC, id DESC LIMIT ?")) {
            ps.setInt(1, utilisateurId);
            ps.setInt(2, limite);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Recharge r = new Recharge();
                    r.setId(rs.getLong("id"));
                    r.setUtilisateurId(rs.getInt("utilisateur_id"));
                    r.setMontant(rs.getBigDecimal("montant"));
                    r.setFournisseur(rs.getString("fournisseur"));
                    r.setStatut(rs.getString("statut"));
                    r.setReferenceFournisseur(rs.getString("reference_fournisseur"));
                    r.setDateCreation(rs.getTimestamp("date_creation"));
                    r.setDateConfirmation(rs.getTimestamp("date_confirmation"));
                    l.add(r);
                }
            }
        }
        return l;
    }

    /**
     * Crédite le compte pour une recharge D17 CONFIRMÉE PAR LE FOURNISSEUR.
     * À n'appeler qu'après vérification cryptographique de la confirmation (voir D17CallbackServlet).
     * Idempotent : un second appel pour la même recharge ne crédite rien et retourne false.
     */
    public boolean confirmerD17(long rechargeId, String referenceFournisseur) throws SQLException {
        if (referenceFournisseur == null || referenceFournisseur.isBlank()) return false;
        try (Connection c = DBConnection.getConnection()) {
            c.setAutoCommit(false);
            try {
                int utilisateurId; BigDecimal montant;
                try (PreparedStatement ps = c.prepareStatement(
                        "SELECT utilisateur_id, montant FROM recharge WHERE id=? AND fournisseur='D17' AND statut='EN_ATTENTE' FOR UPDATE")) {
                    ps.setLong(1, rechargeId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) { c.rollback(); return false; } // inconnue, simulée, ou déjà traitée
                        utilisateurId = rs.getInt("utilisateur_id");
                        montant = rs.getBigDecimal("montant");
                    }
                }
                BigDecimal avant;
                try (PreparedStatement ps = c.prepareStatement("SELECT solde FROM utilisateur WHERE id=? FOR UPDATE")) {
                    ps.setInt(1, utilisateurId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) throw new SQLException("Étudiant introuvable");
                        avant = rs.getBigDecimal("solde");
                    }
                }
                try (PreparedStatement ps = c.prepareStatement("UPDATE utilisateur SET solde = solde + ? WHERE id=?")) {
                    ps.setBigDecimal(1, montant);
                    ps.setInt(2, utilisateurId);
                    ps.executeUpdate();
                }
                try (PreparedStatement ps = c.prepareStatement(
                        "INSERT INTO transaction_compte (utilisateur_id, type_operation, montant, solde_avant, solde_apres, recharge_id) "
                      + "VALUES (?, 'RECHARGE', ?, ?, ?, ?)")) {
                    ps.setInt(1, utilisateurId);
                    ps.setBigDecimal(2, montant);
                    ps.setBigDecimal(3, avant);
                    ps.setBigDecimal(4, avant.add(montant));
                    ps.setLong(5, rechargeId);
                    ps.executeUpdate();
                }
                try (PreparedStatement ps = c.prepareStatement(
                        "UPDATE recharge SET statut='CONFIRMEE', reference_fournisseur=?, date_confirmation=NOW() WHERE id=? AND statut='EN_ATTENTE'")) {
                    ps.setString(1, referenceFournisseur);
                    ps.setLong(2, rechargeId);
                    if (ps.executeUpdate() != 1) throw new SQLException("Recharge déjà traitée");
                }
                try (PreparedStatement ps = c.prepareStatement(
                        "INSERT INTO journal_operation (acteur_id, action, details) VALUES (NULL, 'RECHARGE_CONFIRMEE', ?)")) {
                    ps.setString(1, "recharge=" + rechargeId + " montant=" + montant.toPlainString());
                    ps.executeUpdate();
                }
                c.commit();
                return true;
            } catch (SQLException | RuntimeException e) {
                c.rollback();
                throw e;
            }
        }
    }
}