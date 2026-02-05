package com.iuc.expensetrack.entity;

import jakarta.persistence.*;
import java.util.Date;

@Entity
@Table(name = "alert_budgets")
public class AlertBudget {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id")
    private Long id;

    @Column(name = "alert_date", nullable = false)
    private Date alertDate;

    @Column(name = "exces_montant", nullable = false)
    private Double excesMontant;

    @ManyToOne
    @JoinColumn(name = "budget_id", nullable = false)
    private Budget budget;

    // Constructeurs
    public AlertBudget() {}

    public AlertBudget(Date alertDate, Double excesMontant, Budget budget) {
        this.alertDate = alertDate;
        this.excesMontant = excesMontant;
        this.budget = budget;
    }

    // Getters & Setters
    public Long getId() {
        return id;
    }

    public Date getAlertDate() {
        return alertDate;
    }

    public void setAlertDate(Date alertDate) {
        this.alertDate = alertDate;
    }

    public Double getExcesMontant() {
        return excesMontant;
    }

    public void setExcesMontant(Double excesMontant) {
        this.excesMontant = excesMontant;
    }

    public Budget getBudget() {
        return budget;
    }

    public void setBudget(Budget budget) {
        this.budget = budget;
    }

    // Méthodes
    public String notificationsAlert() {
        return "⚠️ Alerte Budget : Dépassement de " + excesMontant + " FCFA le " + alertDate;
    }

    public double calculateExcessPercentage() {
        return (excesMontant / budget.getMontantLimit()) * 100;
    }
}

