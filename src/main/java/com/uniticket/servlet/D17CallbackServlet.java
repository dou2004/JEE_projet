package com.uniticket.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

/**
 * Réception de la confirmation de paiement envoyée par D17.
 *
 * NON IMPLÉMENTÉ volontairement : tant que la vérification officielle de D17 (signature/clé secrète, appel de
 * vérification côté serveur) n'est pas écrite d'après leur documentation, cette URL refuse TOUT.
 * Aucune requête reçue ici ne peut donc créditer un compte.
 *
 * Quand D17 sera intégré : vérifier l'authenticité de la confirmation, puis appeler
 * new RechargeDAO().confirmerD17(rechargeId, referenceDuFournisseur).
 */
@WebServlet("/d17/confirmation")
public class D17CallbackServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        resp.sendError(501, "Intégration D17 non activée");
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        resp.sendError(405);
    }
}