package com.uniticket.servlet;

import com.uniticket.dao.TicketDAO;
import com.uniticket.model.ScanResult;
import com.uniticket.model.Utilisateur;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.SQLException;

/**
 * Scan / validation des tickets (agent du guichet / responsable).
 * Le débit du repas a lieu ici, au scan, dans TicketDAO.scanner (transaction unique).
 * - GET  : page de validation (scanner QR, saisie, liste des tickets du jour en attente)
 * - POST : scanne un ticket. Avec ajax=1, répond en JSON (sans recharger la page).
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
            dao.expirerTickets();
            req.setAttribute("enAttente", dao.listerAValiderAujourdhui());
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
            dao.expirerTickets();
            ScanResult r = dao.scanner(code, u.getId()); // rôle revérifié en base + débit transactionnel

            if (ajax) {
                resp.setContentType("application/json;charset=UTF-8");
                resp.setHeader("Cache-Control", "no-store");
                StringBuilder json = new StringBuilder("{");
                json.append("\"ok\":").append(r.isOk());
                json.append(",\"statut\":\"").append(r.getStatut().name()).append("\"");
                json.append(",\"message\":\"").append(esc(r.getMessage())).append("\"");
                json.append(",\"code\":\"").append(esc(code)).append("\"");
                if (r.getEtudiantNom() != null) {
                    json.append(",\"etudiant\":\"").append(esc(r.getEtudiantNom())).append("\"");
                    json.append(",\"menu\":\"").append(esc(r.getMenuDescription())).append("\"");
                }
                if (r.getMontant() != null) json.append(",\"montant\":\"").append(r.getMontant().toPlainString()).append("\"");
                if (r.getManquant() != null) json.append(",\"manquant\":\"").append(r.getManquant().toPlainString()).append("\"");
                json.append("}");
                resp.getWriter().write(json.toString());
                return;
            }

            // Mode classique (sans JavaScript)
            if (r.isOk()) {
                req.setAttribute("message", "Ticket " + code + " validé. " + r.getMessage());
            } else {
                req.setAttribute("erreur", r.getMessage());
            }
            req.setAttribute("enAttente", dao.listerAValiderAujourdhui());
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