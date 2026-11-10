package com.uniticket.servlet;

import com.uniticket.dao.UtilisateurDAO;
import com.uniticket.model.Utilisateur;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.SQLException;

/** Inscription d'un nouvel étudiant. */
@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

    // Solde offert à l'inscription (pour les tests / la démonstration)
    private static final double SOLDE_INITIAL = 5.000;

    private final UtilisateurDAO dao = new UtilisateurDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.getRequestDispatcher("/register.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String prenom = trim(req.getParameter("prenom"));
        String nom = trim(req.getParameter("nom"));
        String email = trim(req.getParameter("email")).toLowerCase();
        String mdp = req.getParameter("motDePasse") == null ? "" : req.getParameter("motDePasse");
        String confirmation = req.getParameter("confirmation") == null ? "" : req.getParameter("confirmation");

        String erreur = null;
        if (prenom.isEmpty() || nom.isEmpty() || email.isEmpty() || mdp.isEmpty()) {
            erreur = "Tous les champs sont obligatoires.";
        } else if (!email.matches("^[\\w.+-]+@[\\w-]+(\\.[\\w-]+)+$")) {
            erreur = "L'adresse e-mail n'est pas valide.";
        } else if (mdp.length() < 6) {
            erreur = "Le mot de passe doit contenir au moins 6 caractères.";
        } else if (!mdp.equals(confirmation)) {
            erreur = "Les deux mots de passe ne correspondent pas.";
        }

        try {
            if (erreur == null && dao.emailExiste(email)) {
                erreur = "Un compte existe déjà avec cette adresse e-mail.";
            }
            if (erreur != null) {
                req.setAttribute("erreur", erreur);
                req.getRequestDispatcher("/register.jsp").forward(req, resp);
                return;
            }

            Utilisateur u = new Utilisateur();
            u.setPrenom(prenom);
            u.setNom(nom);
            u.setEmail(email);
            u.setMotDePasse(mdp);
            u.setSolde(SOLDE_INITIAL);
            dao.inscrire(u);
            resp.sendRedirect(req.getContextPath() + "/login?inscrit=1");
        } catch (SQLException e) {
            if ("23000".equals(e.getSQLState())) { // doublon détecté par la base
                req.setAttribute("erreur", "Un compte existe déjà avec cette adresse e-mail.");
                req.getRequestDispatcher("/register.jsp").forward(req, resp);
            } else {
                throw new ServletException(e);
            }
        }
    }

    private static String trim(String s) {
        return s == null ? "" : s.trim();
    }
}
