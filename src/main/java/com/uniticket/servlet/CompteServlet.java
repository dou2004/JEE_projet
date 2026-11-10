package com.uniticket.servlet;

import com.uniticket.dao.UtilisateurDAO;
import com.uniticket.model.Utilisateur;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.SQLException;

/** Paramètres du compte : profil (prénom, nom) et mot de passe. */
@WebServlet("/compte")
public class CompteServlet extends HttpServlet {

    private final UtilisateurDAO dao = new UtilisateurDAO();

    private Utilisateur user(HttpServletRequest req) {
        HttpSession s = req.getSession(false);
        return (s == null) ? null : (Utilisateur) s.getAttribute("user");
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (user(req) == null) { resp.sendRedirect(req.getContextPath() + "/login"); return; }
        req.getRequestDispatcher("/compte.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        Utilisateur u = user(req);
        if (u == null) { resp.sendRedirect(req.getContextPath() + "/login"); return; }
        HttpSession s = req.getSession();
        String action = req.getParameter("action");

        try {
            if ("profil".equals(action)) {
                String prenom = trim(req.getParameter("prenom"));
                String nom = trim(req.getParameter("nom"));
                if (prenom.isEmpty() || nom.isEmpty()) {
                    s.setAttribute("erreur", "Le prénom et le nom sont obligatoires.");
                } else if (prenom.length() > 50 || nom.length() > 50) {
                    s.setAttribute("erreur", "Le prénom et le nom ne doivent pas dépasser 50 caractères.");
                } else {
                    dao.modifierProfil(u.getId(), prenom, nom);
                    Utilisateur frais = dao.trouverParId(u.getId());
                    if (frais != null) s.setAttribute("user", frais);
                    s.setAttribute("message", "Profil mis à jour.");
                }

            } else if ("motdepasse".equals(action)) {
                String ancien = req.getParameter("ancien") == null ? "" : req.getParameter("ancien");
                String nouveau = req.getParameter("nouveau") == null ? "" : req.getParameter("nouveau");
                String confirm = req.getParameter("confirmation") == null ? "" : req.getParameter("confirmation");

                if (ancien.isEmpty() || nouveau.isEmpty()) {
                    s.setAttribute("erreur", "Veuillez remplir tous les champs du mot de passe.");
                } else if (nouveau.length() < 6) {
                    s.setAttribute("erreur", "Le nouveau mot de passe doit contenir au moins 6 caractères.");
                } else if (!nouveau.equals(confirm)) {
                    s.setAttribute("erreur", "La confirmation ne correspond pas au nouveau mot de passe.");
                } else if (nouveau.equals(ancien)) {
                    s.setAttribute("erreur", "Le nouveau mot de passe doit être différent de l'ancien.");
                } else if (dao.changerMotDePasse(u.getId(), ancien, nouveau)) {
                    s.setAttribute("message", "Mot de passe modifié.");
                } else {
                    s.setAttribute("erreur", "L'ancien mot de passe est incorrect.");
                }
            }
        } catch (SQLException e) {
            throw new ServletException(e);
        }
        resp.sendRedirect(req.getContextPath() + "/compte");
    }

    private static String trim(String v) {
        return v == null ? "" : v.trim();
    }
}