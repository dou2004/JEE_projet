package com.uniticket.servlet;

import com.uniticket.dao.RechargeDAO;
import com.uniticket.dao.TransactionDAO;
import com.uniticket.dao.UtilisateurDAO;
import com.uniticket.model.Utilisateur;
import com.uniticket.util.D17Gateway;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.sql.SQLException;

/**
 * Portefeuille de l'étudiant : solde, historique des opérations, demandes de recharge.
 * La recharge est indépendante des réservations. Aucun crédit n'est fait ici : seul RechargeDAO.confirmerD17
 * (après confirmation vérifiée de D17) peut créditer le compte.
 */
@WebServlet("/portefeuille")
public class WalletServlet extends HttpServlet {

    // Bornes d'une recharge (paramètres modifiables)
    private static final BigDecimal MIN = new BigDecimal("1.000");
    private static final BigDecimal MAX = new BigDecimal("500.000");

    private final RechargeDAO rechargeDao = new RechargeDAO();
    private final TransactionDAO transactionDao = new TransactionDAO();

    private Utilisateur user(HttpServletRequest req) {
        HttpSession s = req.getSession(false);
        return (s == null) ? null : (Utilisateur) s.getAttribute("user");
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        Utilisateur u = user(req);
        if (u == null) { resp.sendRedirect(req.getContextPath() + "/login"); return; }
        if (!"ETUDIANT".equals(u.getRole())) { resp.sendRedirect(req.getContextPath() + "/home"); return; }
        try {
            Utilisateur frais = new UtilisateurDAO().trouverParId(u.getId());
            if (frais != null) req.getSession().setAttribute("user", frais);
            req.setAttribute("transactions", transactionDao.listerParUtilisateur(u.getId(), 15));
            req.setAttribute("recharges", rechargeDao.listerParUtilisateur(u.getId(), 8));
            req.setAttribute("d17Actif", D17Gateway.estConfigure());
        } catch (SQLException e) {
            throw new ServletException(e);
        }
        req.getRequestDispatcher("/portefeuille.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        Utilisateur u = user(req);
        if (u == null || !"ETUDIANT".equals(u.getRole())) { resp.sendError(403); return; }

        BigDecimal montant = lireMontant(req);
        if (montant == null) {
            req.getSession().setAttribute("erreur",
                "Montant invalide : choisissez un montant entre " + MIN.intValue() + " et " + MAX.intValue() + " DT.");
            resp.sendRedirect(req.getContextPath() + "/portefeuille");
            return;
        }
        try {
            if (D17Gateway.estConfigure()) {
                // Extension future : créer la demande D17 puis rediriger vers le paiement D17.
                // Le crédit n'aura lieu qu'à la confirmation vérifiée (D17CallbackServlet).
                req.getSession().setAttribute("erreur", "Le paiement D17 n'est pas encore disponible.");
            } else {
                rechargeDao.creerSimulation(u.getId(), montant);
                req.getSession().setAttribute("message",
                    "SIMULATION : demande de recharge de " + montant.toPlainString().replace('.', ',')
                  + " DT enregistrée. D17 n'est pas encore connecté : aucun paiement réel n'a été effectué et votre solde n'a pas changé.");
            }
        } catch (SQLException e) {
            throw new ServletException(e);
        }
        resp.sendRedirect(req.getContextPath() + "/portefeuille");
    }

    /** Lit le montant choisi (préréglage ou saisie libre). Retourne null si invalide. */
    private BigDecimal lireMontant(HttpServletRequest req) {
        String choix = req.getParameter("montant");
        String brut = "autre".equals(choix) ? req.getParameter("autre") : choix;
        if (brut == null) return null;
        try {
            BigDecimal m = new BigDecimal(brut.trim().replace(',', '.')).setScale(3, RoundingMode.UNNECESSARY);
            if (m.compareTo(MIN) < 0 || m.compareTo(MAX) > 0) return null;
            return m;
        } catch (NumberFormatException | ArithmeticException e) {
            return null;
        }
    }
}