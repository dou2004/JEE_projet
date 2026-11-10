package com.uniticket.servlet;

import com.uniticket.dao.MenuDAO;
import com.uniticket.model.Menu;
import com.uniticket.model.Utilisateur;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.Date;
import java.sql.SQLException;

/** Liste des menus (tous les rôles) + CRUD (responsable uniquement). */
@WebServlet("/menus")
public class MenuServlet extends HttpServlet {
    private final MenuDAO dao = new MenuDAO();

    private Utilisateur user(HttpServletRequest req) {
        HttpSession s = req.getSession(false);
        return (s == null) ? null : (Utilisateur) s.getAttribute("user");
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        Utilisateur u = user(req);
        if (u == null) { resp.sendRedirect(req.getContextPath() + "/login"); return; }
        String action = req.getParameter("action");
        try {
            if ("nouveau".equals(action) && "RESPONSABLE".equals(u.getRole())) {
                req.getRequestDispatcher("/menu-form.jsp").forward(req, resp);
            } else if ("modifier".equals(action) && "RESPONSABLE".equals(u.getRole())) {
                req.setAttribute("menu", dao.trouverParId(Integer.parseInt(req.getParameter("id"))));
                req.getRequestDispatcher("/menu-form.jsp").forward(req, resp);
            } else if ("supprimer".equals(action) && "RESPONSABLE".equals(u.getRole())) {
                dao.supprimer(Integer.parseInt(req.getParameter("id")));
                resp.sendRedirect(req.getContextPath() + "/menus");
            } else {
                req.setAttribute("menus", dao.lister());
                req.getRequestDispatcher("/menus.jsp").forward(req, resp);
            }
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        Utilisateur u = user(req);
        if (u == null || !"RESPONSABLE".equals(u.getRole())) { resp.sendError(403); return; }
        try {
            Menu m = new Menu();
            m.setDateMenu(Date.valueOf(req.getParameter("dateMenu")));
            m.setTypeRepas(req.getParameter("typeRepas"));
            m.setDescription(req.getParameter("description"));
            m.setPrix(Double.parseDouble(req.getParameter("prix")));
            m.setQuota(Integer.parseInt(req.getParameter("quota")));
            String id = req.getParameter("id");
            if (id == null || id.isEmpty()) {
                dao.ajouter(m);
            } else {
                m.setId(Integer.parseInt(id));
                dao.modifier(m);
            }
            resp.sendRedirect(req.getContextPath() + "/menus");
        } catch (SQLException | IllegalArgumentException e) {
            throw new ServletException(e);
        }
    }
}
