package com.uniticket.model;

import java.math.BigDecimal;
import java.sql.Timestamp;

public class Recharge {
    private long id;
    private int utilisateurId;
    private BigDecimal montant;
    private String fournisseur;   // D17 | SIMULATION
    private String statut;        // EN_ATTENTE | CONFIRMEE | ECHOUEE | SIMULEE
    private String referenceFournisseur;
    private Timestamp dateCreation;
    private Timestamp dateConfirmation;

    public long getId() { return id; }
    public int getUtilisateurId() { return utilisateurId; }
    public BigDecimal getMontant() { return montant; }
    public String getFournisseur() { return fournisseur; }
    public String getStatut() { return statut; }
    public String getReferenceFournisseur() { return referenceFournisseur; }
    public Timestamp getDateCreation() { return dateCreation; }
    public Timestamp getDateConfirmation() { return dateConfirmation; }

    public void setId(long id) { this.id = id; }
    public void setUtilisateurId(int utilisateurId) { this.utilisateurId = utilisateurId; }
    public void setMontant(BigDecimal montant) { this.montant = montant; }
    public void setFournisseur(String fournisseur) { this.fournisseur = fournisseur; }
    public void setStatut(String statut) { this.statut = statut; }
    public void setReferenceFournisseur(String r) { this.referenceFournisseur = r; }
    public void setDateCreation(Timestamp d) { this.dateCreation = d; }
    public void setDateConfirmation(Timestamp d) { this.dateConfirmation = d; }
}