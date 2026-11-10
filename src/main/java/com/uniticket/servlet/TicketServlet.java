package com.uniticket.servlet;

import com.uniticket.dao.TicketDAO;
import com.uniticket.model.Utilisateur;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.SQLException;

/** GET : mes tickets (étudiant) ou tous les tickets (agent/responsable). POST : réserver (étudiant). */
@WebServlet("/tickets")
public class TicketServlet extends HttpServlet {
    private final TicketDAO dao = new TicketDAO();

    private Utilisateur user(HttpServletRequest req) {
        HttpSession s = req.getSession(false);
        return (s == null) ? null : (Utilisateur) s.getAttribute("user");
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        Utilisateur u = user(req);
        if (u == null) { resp.sendRedirect(req.getContextPath() + "/login"); return; }
        try {
            dao.annulerExpires(); // tickets dont le jour de réservation est dépassé -> annulés + remboursés
            if ("ETUDIANT".equals(u.getRole())) {
                req.setAttribute("tickets", dao.listerParEtudiant(u.getId()));
                // le solde peut avoir changé après un remboursement
                Utilisateur frais = new com.uniticket.dao.UtilisateurDAO().trouverParId(u.getId());
                if (frais != null) req.getSession().setAttribute("user", frais);
            } else {
                req.setAttribute("tickets", dao.listerTous());
            }
            req.getRequestDispatcher("/tickets.jsp").forward(req, resp);
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        Utilisateur u = user(req);
        if (u == null || !"ETUDIANT".equals(u.getRole())) { resp.sendError(403); return; }
        try {
            String code = dao.reserver(u.getId(), Integer.parseInt(req.getParameter("menuId")));
            req.getSession().setAttribute("message", "Ticket réservé : " + code);
            Utilisateur frais = new com.uniticket.dao.UtilisateurDAO().trouverParId(u.getId());
            if (frais != null) req.getSession().setAttribute("user", frais);
        } catch (SQLException e) {
            req.getSession().setAttribute("erreur", e.getMessage());
        }
        resp.sendRedirect(req.getContextPath() + "/tickets");
    }
}