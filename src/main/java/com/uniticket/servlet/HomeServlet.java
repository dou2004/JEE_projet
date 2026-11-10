package com.uniticket.servlet;

import com.uniticket.dao.UtilisateurDAO;
import com.uniticket.model.Utilisateur;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/home")
public class HomeServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession s = req.getSession(false);
        Utilisateur u = (s == null) ? null : (Utilisateur) s.getAttribute("user");
        if (u == null) { resp.sendRedirect(req.getContextPath() + "/login"); return; }
        try {
            // rafraîchir le solde
            Utilisateur frais = new UtilisateurDAO().trouverParId(u.getId());
            if (frais != null) { s.setAttribute("user", frais); }
        } catch (SQLException e) {
            throw new ServletException(e);
        }
        req.getRequestDispatcher("/home.jsp").forward(req, resp);
    }
}
