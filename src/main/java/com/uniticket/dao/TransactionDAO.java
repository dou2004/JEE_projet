
package com.uniticket.dao;

import com.uniticket.model.TransactionCompte;
import com.uniticket.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class TransactionDAO {

    /**
     * Derniers mouvements du compte d'un étudiant.
     */
    public List<TransactionCompte> listerParUtilisateur(
            int utilisateurId, int limite) throws SQLException {

        List<TransactionCompte> l = new ArrayList<>();

        String sql =
            "SELECT id, type AS type_operation, montant, " +
            "solde_avant, solde_apres, date_operation " +
            "FROM transaction_compte " +
            "WHERE utilisateur_id=? " +
            "ORDER BY date_operation DESC, id DESC LIMIT ?";

        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {

            ps.setInt(1, utilisateurId);
            ps.setInt(2, limite);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    TransactionCompte t = new TransactionCompte();

                    t.setId(rs.getLong("id"));
                    t.setTypeOperation(rs.getString("type_operation"));
                    t.setMontant(rs.getBigDecimal("montant"));
                    t.setSoldeAvant(rs.getBigDecimal("solde_avant"));
                    t.setSoldeApres(rs.getBigDecimal("solde_apres"));
                    t.setDateOperation(rs.getTimestamp("date_operation"));

                    l.add(t);
                }
            }
        }

        return l;
    }
}
