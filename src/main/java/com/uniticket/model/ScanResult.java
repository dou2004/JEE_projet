package com.uniticket.model;

import java.math.BigDecimal;

/** Résultat d'un scan de ticket au guichet (ne contient aucune donnée sensible inutile). */
public class ScanResult {

    public enum Statut {
        OK, INTROUVABLE, DEJA_UTILISE, ANNULE, EXPIRE, PAS_ENCORE_VALABLE,
        SOLDE_INSUFFISANT, NON_AUTORISE, INVALIDE
    }

    private Statut statut;
    private String message;
    private String code;
    private String etudiantNom;
    private String menuDescription;
    private BigDecimal montant;   // prix du repas
    private BigDecimal manquant;  // montant manquant si solde insuffisant

    public static ScanResult of(Statut statut, String message) {
        ScanResult r = new ScanResult();
        r.statut = statut;
        r.message = message;
        return r;
    }

    public boolean isOk() { return statut == Statut.OK; }

    public Statut getStatut() { return statut; }
    public String getMessage() { return message; }
    public String getCode() { return code; }
    public String getEtudiantNom() { return etudiantNom; }
    public String getMenuDescription() { return menuDescription; }
    public BigDecimal getMontant() { return montant; }
    public BigDecimal getManquant() { return manquant; }

    public void setStatut(Statut statut) { this.statut = statut; }
    public void setMessage(String message) { this.message = message; }
    public void setCode(String code) { this.code = code; }
    public void setEtudiantNom(String etudiantNom) { this.etudiantNom = etudiantNom; }
    public void setMenuDescription(String menuDescription) { this.menuDescription = menuDescription; }
    public void setMontant(BigDecimal montant) { this.montant = montant; }
    public void setManquant(BigDecimal manquant) { this.manquant = manquant; }
}