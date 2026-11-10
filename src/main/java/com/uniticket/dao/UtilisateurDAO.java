package com.uniticket.dao;

import com.uniticket.model.Utilisateur;
import com.uniticket.util.DBConnection;
import java.sql.*;

public class UtilisateurDAO {

    public Utilisateur authentifier(String email, String motDePasse) throws SQLException {
        String sql = "SELECT * FROM utilisateur WHERE email=? AND mot_de_passe=?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, email);
            ps.setString(2, motDePasse);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return map(rs);
            }
        }
        return null;
    }

    public Utilisateur trouverParId(int id) throws SQLException {
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement("SELECT * FROM utilisateur WHERE id=?")) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return map(rs);
            }
        }
        return null;
    }

    /** Vrai si un compte existe déjà avec cet email. */
    public boolean emailExiste(String email) throws SQLException {
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement("SELECT 1 FROM utilisateur WHERE email=?")) {
            ps.setString(1, email);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    /** Crée un compte (rôle ETUDIANT). */
    public void inscrire(Utilisateur u) throws SQLException {
        String sql = "INSERT INTO utilisateur (nom, prenom, email, mot_de_passe, role, solde) VALUES (?,?,?,?,'ETUDIANT',?)";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, u.getNom());
            ps.setString(2, u.getPrenom());
            ps.setString(3, u.getEmail());
            ps.setString(4, u.getMotDePasse());
            ps.setDouble(5, u.getSolde());
            ps.executeUpdate();
        }
    }

    private Utilisateur map(ResultSet rs) throws SQLException {
        Utilisateur u = new Utilisateur();
        u.setId(rs.getInt("id"));
        u.setNom(rs.getString("nom"));
        u.setPrenom(rs.getString("prenom"));
        u.setEmail(rs.getString("email"));
        u.setMotDePasse(rs.getString("mot_de_passe"));
        u.setRole(rs.getString("role"));
        u.setSolde(rs.getDouble("solde"));
        return u;
    }
    /** Met à jour le prénom et le nom. */
    public boolean modifierProfil(int id, String prenom, String nom) throws SQLException {
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement("UPDATE utilisateur SET prenom=?, nom=? WHERE id=?")) {
            ps.setString(1, prenom);
            ps.setString(2, nom);
            ps.setInt(3, id);
            return ps.executeUpdate() > 0;
        }
    }

    /** Change le mot de passe si l'ancien est correct. Retourne false si l'ancien est faux. */
    public boolean changerMotDePasse(int id, String ancien, String nouveau) throws SQLException {
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(
                 "UPDATE utilisateur SET mot_de_passe=? WHERE id=? AND mot_de_passe=?")) {
            ps.setString(1, hasher(nouveau));
            ps.setInt(2, id);
            ps.setString(3, hasher(ancien));
            return ps.executeUpdate() > 0;
        }
    }

    /** À adapter : doit appliquer le même traitement que la connexion (ici, mot de passe en clair). */
    private static String hasher(String mdp) {
        return mdp;
    }
}
