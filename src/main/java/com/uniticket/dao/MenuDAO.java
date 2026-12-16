package com.uniticket.dao;

import com.uniticket.model.Menu;
import com.uniticket.util.DBConnection;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class MenuDAO {

    public List<Menu> lister() throws SQLException {
        List<Menu> liste = new ArrayList<>();
        String sql = "SELECT * FROM menu WHERE date_menu >= CURDATE() ORDER BY date_menu, type_repas";
        try (Connection c = DBConnection.getConnection();
             Statement st = c.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) liste.add(map(rs));
        }
        return liste;
    }

    public Menu trouverParId(int id) throws SQLException {
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement("SELECT * FROM menu WHERE id=?")) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return map(rs);
            }
        }
        return null;
    }

    public void ajouter(Menu m) throws SQLException {
        String sql = "INSERT INTO menu (date_menu,type_repas,description,prix,quota) VALUES (?,?,?,?,?)";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setDate(1, m.getDateMenu());
            ps.setString(2, m.getTypeRepas());
            ps.setString(3, m.getDescription());
            ps.setDouble(4, m.getPrix());
            ps.setInt(5, m.getQuota());
            ps.executeUpdate();
        }
    }

    /** Comme ajouter(), mais retourne l'id du menu créé (nécessaire pour nommer sa photo). */
    public int ajouterEtRetournerId(Menu m) throws SQLException {
        String sql = "INSERT INTO menu (date_menu,type_repas,description,prix,quota) VALUES (?,?,?,?,?)";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setDate(1, m.getDateMenu());
            ps.setString(2, m.getTypeRepas());
            ps.setString(3, m.getDescription());
            ps.setDouble(4, m.getPrix());
            ps.setInt(5, m.getQuota());
            ps.executeUpdate();
            try (ResultSet k = ps.getGeneratedKeys()) {
                return k.next() ? k.getInt(1) : 0;
            }
        }
    }

    public void modifier(Menu m) throws SQLException {
        String sql = "UPDATE menu SET date_menu=?, type_repas=?, description=?, prix=?, quota=? WHERE id=?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setDate(1, m.getDateMenu());
            ps.setString(2, m.getTypeRepas());
            ps.setString(3, m.getDescription());
            ps.setDouble(4, m.getPrix());
            ps.setInt(5, m.getQuota());
            ps.setInt(6, m.getId());
            ps.executeUpdate();
        }
    }

    public void supprimer(int id) throws SQLException {
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement("DELETE FROM menu WHERE id=?")) {
            ps.setInt(1, id);
            ps.executeUpdate();
        }
    }

    private Menu map(ResultSet rs) throws SQLException {
        Menu m = new Menu();
        m.setId(rs.getInt("id"));
        m.setDateMenu(rs.getDate("date_menu"));
        m.setTypeRepas(rs.getString("type_repas"));
        m.setDescription(rs.getString("description"));
        m.setPrix(rs.getDouble("prix"));
        m.setQuota(rs.getInt("quota"));
        return m;
    }
}
