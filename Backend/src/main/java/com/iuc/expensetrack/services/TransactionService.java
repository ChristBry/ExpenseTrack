package com.iuc.expensetrack.services;

import com.iuc.expensetrack.dto.MonthlyStatDTO;
import com.iuc.expensetrack.entity.Category;
import com.iuc.expensetrack.entity.Transaction;
import com.iuc.expensetrack.entity.User;
import com.iuc.expensetrack.repository.TransactionRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import jakarta.transaction.Transactional;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.Calendar;
import java.util.Date;
import java.util.List;

@Service
public class TransactionService {

    @Autowired
    private TransactionRepository transactionRepository;

    // Create Transaction
    public Transaction createTransaction(Transaction transaction) {
        return transactionRepository.save(transaction);
    }

    // List Transactions by User
    public List<Transaction> getTransactionsByUser(User user) {
        return transactionRepository.findByUser(user);
    }

    @Transactional
    public Transaction updateTransaction(Long id, Transaction updatedData) {
        return transactionRepository.findById(id).map(existingTx -> {
            existingTx.setMontant(updatedData.getMontant());
            existingTx.setDescription(updatedData.getDescription());
            existingTx.setDate(updatedData.getDate());
            existingTx.setType(updatedData.getType());
            existingTx.setCategory(updatedData.getCategory());
            return transactionRepository.save(existingTx);
        }).orElseThrow(() -> new RuntimeException("Transaction introuvable avec l'id : " + id));
    }

    // List Transactions by Category
    public List<Transaction> getTransactionsByCategory(Category category) {
        return transactionRepository.findByCategory(category);
    }

    // List Transactions by Type
    public List<Transaction> getTransactionsByType(String type) {
        return transactionRepository.findByType(type);
    }

    // Total Transactions by User
    public Double calculateTotal(User user) {
        return transactionRepository.calculateTotalByUser(user);
    }

    public Double calculateTotalByType(User user, String type) {
        return transactionRepository.calculateTotalByUserAndType(user, type);
    }

    public Double calculateTotalByCategory(User user, Category category) {
        return transactionRepository.calculateTotalByUserAndCategory(user, category);
    }

    public List<Transaction> getTransactionsByCategoryAndType(Category category, String type) {
        return transactionRepository.findByCategoryAndType(category, type);
    }

    public void deleteTransaction(Long id) {
        transactionRepository.deleteById(id);
    }

    public List<Transaction> getTransactionsByUserAndDate(User user, LocalDate date) {
        LocalDateTime startOfDay = date.atStartOfDay();
        LocalDateTime endOfDay = date.atTime(LocalTime.MAX);
        return transactionRepository.findByUserAndDateBetween(user, startOfDay, endOfDay);
    }

    public List<Transaction> getTransactionsByUserCategory(User user, Category category) {
        return transactionRepository.findByUserAndCategory(user, category);
    }

    public Double getTotalByCategoryAndType(Long userId, Integer categoryId, String type) {
        Double total = transactionRepository.sumByUserIdAndCategoryIdAndType(userId, categoryId, type);
        return (total != null) ? total : 0.0;
    }

    public List<MonthlyStatDTO> getMonthlyDashboardStats(Long userId) {
        // Calcul de la date d'il y a 6 mois
        Calendar cal = Calendar.getInstance();
        cal.add(Calendar.MONTH, -6);
        Date sixMonthsAgo = cal.getTime();

        return transactionRepository.getMonthlyStats(userId, sixMonthsAgo);
    }

}
