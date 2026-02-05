package com.iuc.expensetrack.entity;

import jakarta.persistence.*;

import java.util.Date;
import java.util.List;

@Entity
@Table(name = "budgets")
public class Budget {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id")
    private Long id;

    @Column(name = "mois", nullable = false)
    private Date mois;

    @Column(name = "montant_limit", nullable = false)
    private Double montantLimit;

    @Transient
    private Double consommation = 0.0;

    @ManyToOne
    @JoinColumn(name = "category_id", nullable = false)
    private Category category;

    @ManyToOne
    @JoinColumn(name = "user_id", nullable = false)
    private User user;

    // @OneToMany(mappedBy = "budget", cascade = CascadeType.ALL)
    // private List<AlertBudget> alerts;

    // Constructeurs
    public Budget() {}

    public Budget(Date mois, Double montantLimit, Category category, User user) {
        this.mois = mois;
        this.montantLimit = montantLimit;
        this.category = category;
        this.user = user;
    }

    // Getters & Setters
    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public Date getMois() {
        return mois;
    }

    public void setMois(Date mois) {
        this.mois = mois;
    }

    public Double getMontantLimit() {
        return montantLimit;
    }

    public void setMontantLimit(Double montantLimit) {
        this.montantLimit = montantLimit;
    }

    public Double getConsommation() {
        return consommation;
    }

    public void setConsommation(Double consommation) {
        this.consommation = consommation;
    }

    public Category getCategory() {
        return category;
    }

    public void setCategory(Category category) {
        this.category = category;
    }

    public User getUser() {
        return user;
    }

    public void setUser(User user) {
        this.user = user;
    }

    /* public List<AlertBudget> getAlerts() {
        return alerts;
    }

    public void setAlerts(List<AlertBudget> alerts) {
        this.alerts = alerts;
    } */

    // Méthodes
    public boolean checkBudget(List<Transaction> transactions) {
        double total = transactions.stream()
                .filter(t -> t.getCategory().equals(this.category) && t.getDate().getMonth() == this.mois.getMonth())
                .mapToDouble(Transaction::getMontant)
                .sum();
        return total > this.montantLimit;
    }

    public String generateRapport(List<Transaction> transactions, String mode) {
        StringBuilder rapport = new StringBuilder("Rapport Budget - " + mode + "\n");
        if ("mois".equalsIgnoreCase(mode)) {
            rapport.append("Mois : ").append(this.mois).append("\n");
        }
        if ("category".equalsIgnoreCase(mode)) {
            rapport.append("Catégorie : ").append(this.category.getName()).append("\n");
        }
        double total = transactions.stream()
                .filter(t -> t.getCategory().equals(this.category))
                .mapToDouble(Transaction::getMontant)
                .sum();
        rapport.append("Total Dépenses : ").append(total).append(" FCFA\n");
        rapport.append("Limite : ").append(this.montantLimit).append(" FCFA\n");
        return rapport.toString();
    }

    public double calculateProgress(List<Transaction> transactions) {
        double total = transactions.stream()
                .filter(t -> t.getCategory().equals(this.category) && t.getDate().getMonth() == this.mois.getMonth())
                .mapToDouble(Transaction::getMontant)
                .sum();
        return (total / this.montantLimit) * 100; // en pourcentage
    }

    public double remainingBudget(List<Transaction> transactions) {
        double total = transactions.stream()
                .filter(t -> t.getCategory().equals(this.category))
                .mapToDouble(Transaction::getMontant)
                .sum();
        return this.montantLimit - total;
    }
}

