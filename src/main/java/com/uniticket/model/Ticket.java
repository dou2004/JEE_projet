package com.uniticket.model;

import java.sql.Timestamp;

public class Ticket {
    private int id, etudiantId, menuId;
    private String code, statut, menuDescription, etudiantNom;
    private Timestamp dateReservation;

    public Ticket() {}

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public int getEtudiantId() { return etudiantId; }
    public void setEtudiantId(int etudiantId) { this.etudiantId = etudiantId; }
    public int getMenuId() { return menuId; }
    public void setMenuId(int menuId) { this.menuId = menuId; }
    public String getCode() { return code; }
    public void setCode(String code) { this.code = code; }
    public String getStatut() { return statut; }
    public void setStatut(String statut) { this.statut = statut; }
    public String getMenuDescription() { return menuDescription; }
    public void setMenuDescription(String d) { this.menuDescription = d; }
    public String getEtudiantNom() { return etudiantNom; }
    public void setEtudiantNom(String n) { this.etudiantNom = n; }
    public Timestamp getDateReservation() { return dateReservation; }
    public void setDateReservation(Timestamp d) { this.dateReservation = d; }
}
