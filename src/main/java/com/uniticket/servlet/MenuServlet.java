package com.uniticket.servlet;

import com.uniticket.dao.MenuDAO;
import com.uniticket.model.Menu;
import com.uniticket.model.Utilisateur;
import com.uniticket.util.PhotoStorage;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.awt.image.BufferedImage;
import java.io.IOException;
import java.io.InputStream;
import java.sql.Date;
import java.sql.SQLException;

/** Liste des menus (tous les rôles) + CRUD avec photo (responsable uniquement). */
@WebServlet("/menus")
@MultipartConfig(maxFileSize = 3 * 1024 * 1024, maxRequestSize = 4 * 1024 * 1024, fileSizeThreshold = 1024 * 1024)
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
                int id = Integer.parseInt(req.getParameter("id"));
                req.setAttribute("menu", dao.trouverParId(id));
                req.setAttribute("photoVersion", PhotoStorage.version(id));
                req.getRequestDispatcher("/menu-form.jsp").forward(req, resp);
            } else if ("supprimer".equals(action) && "RESPONSABLE".equals(u.getRole())) {
                int id = Integer.parseInt(req.getParameter("id"));
                dao.supprimer(id);
                PhotoStorage.supprimer(id);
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

        Menu m = new Menu();
        int idExistant = 0;
        try {
            // lecture des champs (une exception de taille de fichier est levée ici si l'envoi dépasse la limite)
            String id = req.getParameter("id");
            if (id != null && !id.isEmpty()) { idExistant = Integer.parseInt(id); m.setId(idExistant); }
            m.setDateMenu(Date.valueOf(req.getParameter("dateMenu")));
            m.setTypeRepas(req.getParameter("typeRepas"));
            m.setDescription(req.getParameter("description"));
            m.setPrix(Double.parseDouble(req.getParameter("prix")));
            m.setQuota(Integer.parseInt(req.getParameter("quota")));
        } catch (IllegalArgumentException | IllegalStateException e) {
            retourFormulaire(req, resp, m, idExistant, "Vérifiez les champs : date, prix et quota doivent être valides (photo : 3 Mo maximum).");
            return;
        }
        if (m.getPrix() < 0 || m.getQuota() < 0) {
            retourFormulaire(req, resp, m, idExistant, "Le prix et le quota ne peuvent pas être négatifs.");
            return;
        }

        // photo facultative : validée AVANT toute écriture en base
        BufferedImage photo = null;
        try {
            Part part = req.getPart("photo");
            if (part != null && part.getSize() > 0) {
                try (InputStream in = part.getInputStream()) { photo = PhotoStorage.lireEtValider(in); }
            }
        } catch (PhotoStorage.PhotoInvalideException e) {
            retourFormulaire(req, resp, m, idExistant, e.getMessage());
            return;
        } catch (IllegalStateException e) {
            retourFormulaire(req, resp, m, idExistant, "Image trop lourde : 3 Mo maximum.");
            return;
        }

        try {
            if (idExistant == 0) {
                m.setId(dao.ajouterEtRetournerId(m));
            } else {
                dao.modifier(m);
            }
        } catch (SQLException e) {
            throw new ServletException(e);
        }

        HttpSession session = req.getSession();
        try {
            if (photo != null) {
                PhotoStorage.sauver(m.getId(), photo);
            } else if ("1".equals(req.getParameter("supprimerPhoto"))) {
                PhotoStorage.supprimer(m.getId());
            }
            session.setAttribute("message", "Menu enregistré.");
        } catch (IOException | RuntimeException e) {
            log("UniTicket : échec d'enregistrement de la photo du menu " + m.getId()
                + " dans " + PhotoStorage.dossier(), e);
            session.setAttribute("erreur", "Menu enregistré, mais la photo n'a pas pu être sauvegardée. Dossier : "
                + PhotoStorage.dossier() + " - cause : " + e.getClass().getSimpleName()
                + (e.getMessage() != null ? " (" + e.getMessage() + ")" : "") + ".");
        }
        resp.sendRedirect(req.getContextPath() + "/menus");
    }

    /** Réaffiche le formulaire avec un message et les valeurs saisies. */
    private void retourFormulaire(HttpServletRequest req, HttpServletResponse resp, Menu m, int id, String message)
            throws ServletException, IOException {
        req.setAttribute("erreur", message);
        req.setAttribute("menu", m);
        req.setAttribute("photoVersion", id > 0 ? PhotoStorage.version(id) : 0L);
        req.getRequestDispatcher("/menu-form.jsp").forward(req, resp);
    }
}