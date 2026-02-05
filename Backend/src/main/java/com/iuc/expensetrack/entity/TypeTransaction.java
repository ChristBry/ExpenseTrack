package com.iuc.expensetrack.entity;

public enum TypeTransaction {
    CREDIT, 
    DEBIT;

    @com.fasterxml.jackson.annotation.JsonCreator
    public static TypeTransaction fromString(String value) {
        return TypeTransaction.valueOf(value.toUpperCase());
    }
}
