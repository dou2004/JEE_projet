package com.uniticket.model;

import java.math.BigDecimal;
import java.sql.Date;
import java.sql.Timestamp;

public class Ticket {
    private int id, etudiantId, menuId;
    private String code, statut, menuDescription, etudiantNom, typeRepas;
    private Timestamp dateReservation, dateRetrait;
    private Date dateMenu;          // jour de retrait du repas (date du menu)
    private BigDecimal menuPrix;    // prix du repas, débité au scan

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

    public Timestamp getDateRetrait() { return dateRetrait; }
    public void setDateRetrait(Timestamp d) { this.dateRetrait = d; }
    public Date getDateMenu() { return dateMenu; }
    public void setDateMenu(Date d) { this.dateMenu = d; }
    public String getTypeRepas() { return typeRepas; }
    public void setTypeRepas(String t) { this.typeRepas = t; }
    public BigDecimal getMenuPrix() { return menuPrix; }
    public void setMenuPrix(BigDecimal p) { this.menuPrix = p; }
}