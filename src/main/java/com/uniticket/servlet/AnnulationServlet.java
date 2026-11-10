package com.uniticket.servlet;

import com.uniticket.dao.TicketDAO;
import com.uniticket.model.Utilisateur;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.SQLException;

/** POST : annulation d'un ticket par l'agent du guichet ou le responsable. */
@WebServlet("/annuler")
public class AnnulationServlet extends HttpServlet {

    private final TicketDAO dao = new TicketDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        HttpSession s = req.getSession(false);
        Utilisateur u = (s == null) ? null : (Utilisateur) s.getAttribute("user");
        if (u == null) { resp.sendRedirect(req.getContextPath() + "/login"); return; }
        if ("ETUDIANT".equals(u.getRole())) { resp.sendError(403); return; }

        String code = req.getParameter("code") == null ? "" : req.getParameter("code").trim().toUpperCase();
        try {
            if (!code.isEmpty() && dao.annuler(code)) {
                s.setAttribute("message", "Ticket " + code + " annulé. L'étudiant a été remboursé.");
            } else {
                s.setAttribute("erreur", "Ce ticket ne peut pas être annulé (introuvable, déjà utilisé ou déjà annulé).");
            }
        } catch (SQLException e) {
            throw new ServletException(e);
        }
        resp.sendRedirect(req.getContextPath() + "/tickets");
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        resp.sendRedirect(req.getContextPath() + "/tickets");
    }
}