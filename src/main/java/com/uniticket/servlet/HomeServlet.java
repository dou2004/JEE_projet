package com.uniticket.servlet;

import com.uniticket.dao.MenuDAO;
import com.uniticket.dao.TicketDAO;
import com.uniticket.dao.UtilisateurDAO;
import com.uniticket.model.Utilisateur;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/home")
public class HomeServlet extends HttpServlet {
    private final MenuDAO menuDao = new MenuDAO();
    private final TicketDAO ticketDao = new TicketDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession s = req.getSession(false);
        Utilisateur u = (s == null) ? null : (Utilisateur) s.getAttribute("user");
        if (u == null) { resp.sendRedirect(req.getContextPath() + "/login"); return; }
        try {
            // rafraîchir le solde (inchangé)
            Utilisateur frais = new UtilisateurDAO().trouverParId(u.getId());
            if (frais != null) { s.setAttribute("user", frais); u = frais; }

            // mêmes menus que la page /menus
            req.setAttribute("menus", menuDao.lister());

            // derniers tickets de l'étudiant (les plus récents d'abord)
            if ("ETUDIANT".equals(u.getRole())) {
                ticketDao.expirerTickets();
                req.setAttribute("tickets", ticketDao.listerParEtudiant(u.getId()));
            }
        } catch (SQLException e) {
            throw new ServletException(e);
        }
        req.getRequestDispatcher("/home.jsp").forward(req, resp);
    }
}