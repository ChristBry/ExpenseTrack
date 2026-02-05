package com.iuc.expensetrack.dto;

public class MonthlyStatDTO {

    private String month;
    private Double income;
    private Double expense;

    public MonthlyStatDTO(String month, Double income, Double expense) {
        this.month = month;
        this.income = (income != null) ? income : 0.0;
        this.expense = (expense != null) ? expense : 0.0;
    }

    public MonthlyStatDTO() {}

    // Getters
    public String getMonth() { return month; }
    public Double getIncome() { return income; }
    public Double getExpense() { return expense; }
    
    // Setters
    public void setMonth(String month) { this.month = month; }
    public void setIncome(Double income) { this.income = income; }
    public void setExpense(Double expense) { this.expense = expense; }
} 