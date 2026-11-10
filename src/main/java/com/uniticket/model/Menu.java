package com.uniticket.model;

import java.sql.Date;

public class Menu {
    private int id, quota;
    private Date dateMenu;
    private String typeRepas, description;
    private double prix;

    public Menu() {}

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public int getQuota() { return quota; }
    public void setQuota(int quota) { this.quota = quota; }
    public Date getDateMenu() { return dateMenu; }
    public void setDateMenu(Date dateMenu) { this.dateMenu = dateMenu; }
    public String getTypeRepas() { return typeRepas; }
    public void setTypeRepas(String typeRepas) { this.typeRepas = typeRepas; }
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
    public double getPrix() { return prix; }
    public void setPrix(double prix) { this.prix = prix; }
}
