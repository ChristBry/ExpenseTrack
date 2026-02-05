package com.iuc.expensetrack.entity;

import jakarta.persistence.*;
import java.util.Date;
import java.util.List;
import java.util.stream.Collectors;

@Entity
@Table(name = "transactions")
public class Transaction {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id")
    private Long id;

    @Column(name = "date", nullable = false)
    private Date date;

    @Column(name = "montant", nullable = false)
    private Double montant;

    @Column(name = "description")
    private String description;

   
    @Column(name = "type", nullable = false)
    private String type;

    @ManyToOne
    @JoinColumn(name = "user_id", nullable = false)
    private User user;

    @ManyToOne
    @JoinColumn(name = "category_id")
    private Category category;

    // Constructeurs
    public Transaction() {}

    public Transaction(Date date, Double montant, String description, String type, Category category, User user) {
        this.date = date;
        this.montant = montant;
        this.description = description;
        this.type = type;
        this.category = category;
        this.user = user;
    }

    // Getters et Setters
    public Long getId() {
        return id;
    }

    public Date getDate() {
        return date;
    }

    public void setDate(Date date) {
        this.date = date;
    }

    public Double getMontant() {
        return montant;
    }

    public void setMontant(Double montant) {
        this.montant = montant;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public String getType() {
        return type;
    }

    public void setType(String type) {
        this.type = type;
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

    // Méthodes métier
    public static Transaction createTransaction(Date date, Double montant, String description, String type, Category category, User user) {
        return new Transaction(date, montant, description, type, category, user);
    }

    public static List<Transaction> getTransactions(User user, List<Transaction> allTransactions) {
        return allTransactions.stream()
                .filter(t -> t.getUser().equals(user))
                .collect(Collectors.toList());
    }

    // Méthodes supplémentaires pertinentes
    public static Double calculateTotal(User user, List<Transaction> allTransactions) {
        return getTransactions(user, allTransactions).stream()
                .mapToDouble(Transaction::getMontant)
                .sum();
    }

    public static List<Transaction> filterByCategory(User user, Category category, List<Transaction> allTransactions) {
        return getTransactions(user, allTransactions).stream()
                .filter(t -> t.getCategory().equals(category))
                .collect(Collectors.toList());
    }

    public static List<Transaction> filterByType(User user, String type, List<Transaction> allTransactions) {
        return getTransactions(user, allTransactions).stream()
                .filter(t -> t.getType().equals(type))
                .collect(Collectors.toList());
    }
}



