package com.uniticket.model;

import java.math.BigDecimal;
import java.sql.Timestamp;

/** Mouvement d'argent sur le compte d'un étudiant (paiement de repas, remboursement, recharge). */
public class TransactionCompte {
    private long id;
    private String typeOperation;  // PAIEMENT_REPAS | REMBOURSEMENT | RECHARGE
    private BigDecimal montant;
    private BigDecimal soldeAvant;
    private BigDecimal soldeApres;
    private Timestamp dateOperation;

    public long getId() { return id; }
    public String getTypeOperation() { return typeOperation; }
    public BigDecimal getMontant() { return montant; }
    public BigDecimal getSoldeAvant() { return soldeAvant; }
    public BigDecimal getSoldeApres() { return soldeApres; }
    public Timestamp getDateOperation() { return dateOperation; }

    public void setId(long id) { this.id = id; }
    public void setTypeOperation(String t) { this.typeOperation = t; }
    public void setMontant(BigDecimal m) { this.montant = m; }
    public void setSoldeAvant(BigDecimal s) { this.soldeAvant = s; }
    public void setSoldeApres(BigDecimal s) { this.soldeApres = s; }
    public void setDateOperation(Timestamp d) { this.dateOperation = d; }
}