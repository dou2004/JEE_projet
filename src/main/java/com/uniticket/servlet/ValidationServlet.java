package com.uniticket.servlet;

import com.uniticket.dao.TicketDAO;
import com.uniticket.model.Ticket;
import com.uniticket.model.Utilisateur;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.SQLException;

/**
 * Validation des tickets (agent du guichet / responsable).
 * - GET  : page de validation (scanner QR, saisie, liste des tickets en attente)
 * - POST : valide un ticket. Avec ajax=1, répond en JSON (sans recharger la page).
 */
@WebServlet("/valider")
public class ValidationServlet extends HttpServlet {

    private final TicketDAO dao = new TicketDAO();

    private Utilisateur user(HttpServletRequest req) {
        HttpSession s = req.getSession(false);
        return (s == null) ? null : (Utilisateur) s.getAttribute("user");
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        Utilisateur u = user(req);
        if (u == null) { resp.sendRedirect(req.getContextPath() + "/login"); return; }
        if ("ETUDIANT".equals(u.getRole())) { resp.sendError(403); return; }
        try {
            dao.annulerExpires();
            req.setAttribute("enAttente", dao.listerParStatut("RESERVE"));
        } catch (SQLException e) {
            throw new ServletException(e);
        }
        req.getRequestDispatcher("/valider.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        Utilisateur u = user(req);
        if (u == null || "ETUDIANT".equals(u.getRole())) { resp.sendError(403); return; }

        String code = req.getParameter("code") == null ? "" : req.getParameter("code").trim().toUpperCase();
        boolean ajax = "1".equals(req.getParameter("ajax"));

        try {
            dao.annulerExpires(); // un ticket périmé devient "annulé"
            Ticket t = code.isEmpty() ? null : dao.trouverParCode(code);
            boolean ok = false;
            String message;

            if (t == null) {
                message = "Aucun ticket ne correspond à ce code.";
            } else if ("VALIDE".equals(t.getStatut())) {
                message = "Ce ticket a déjà été utilisé.";
            } else if ("ANNULE".equals(t.getStatut())) {
                message = "Ce ticket a été annulé.";
            } else if (dao.valider(code)) {
                ok = true;
                message = "Ticket validé.";
            } else {
                message = "Ce ticket a déjà été utilisé."; // validé entre-temps par un autre agent
            }

            if (ajax) {
                resp.setContentType("application/json;charset=UTF-8");
                resp.setHeader("Cache-Control", "no-store");
                StringBuilder json = new StringBuilder("{");
                json.append("\"ok\":").append(ok);
                json.append(",\"message\":\"").append(esc(message)).append("\"");
                json.append(",\"code\":\"").append(esc(code)).append("\"");
                if (t != null) {
                    json.append(",\"etudiant\":\"").append(esc(t.getEtudiantNom())).append("\"");
                    json.append(",\"menu\":\"").append(esc(t.getMenuDescription())).append("\"");
                }
                json.append("}");
                resp.getWriter().write(json.toString());
                return;
            }

            // Mode classique (sans JavaScript)
            if (ok) {
                req.setAttribute("message", "Ticket " + code + " validé.");
            } else {
                req.setAttribute("erreur", message);
            }
            req.setAttribute("enAttente", dao.listerParStatut("RESERVE"));
            req.getRequestDispatcher("/valider.jsp").forward(req, resp);

        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }

    /** Échappement minimal pour insérer du texte dans une chaîne JSON. */
    private static String esc(String s) {
        if (s == null) return "";
        StringBuilder sb = new StringBuilder();
        for (char c : s.toCharArray()) {
            switch (c) {
                case '"': sb.append("\\\""); break;
                case '\\': sb.append("\\\\"); break;
                case '\n': sb.append("\\n"); break;
                case '\r': sb.append("\\r"); break;
                case '\t': sb.append("\\t"); break;
                default:
                    if (c < 0x20) sb.append(String.format("\\u%04x", (int) c));
                    else sb.append(c);
            }
        }
        return sb.toString();
    }
}