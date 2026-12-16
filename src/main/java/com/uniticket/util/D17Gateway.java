package com.uniticket.util;

/**
 * Point d'intégration du fournisseur de paiement D17.
 *
 * L'intégration officielle n'est PAS encore réalisée : ni la documentation ni les identifiants marchands ne sont disponibles.
 * Tant que estConfigure() retourne false, WalletServlet enregistre uniquement des SIMULATIONS (aucun crédit).
 *
 * Pour brancher D17 : (1) implémenter la création du paiement (redirection vers D17) ici,
 * (2) implémenter la vérification de la confirmation dans D17CallbackServlet selon la documentation officielle,
 * (3) alors seulement, faire retourner true à estConfigure().
 */
public final class D17Gateway {
    private D17Gateway() {}

    public static boolean estConfigure() { return false; }
}