package com.iuc.expensetrack.controller;

import com.iuc.expensetrack.dto.MonthlyStatDTO;
import com.iuc.expensetrack.entity.Category;
import com.iuc.expensetrack.entity.Transaction;
import com.iuc.expensetrack.entity.User;
import com.iuc.expensetrack.services.TransactionService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.util.List;

@RestController
@CrossOrigin(origins = "*")
@RequestMapping("/api/transactions")
public class TransactionController {

    @Autowired
    private TransactionService transactionService;

    @PostMapping("/create")
    public Transaction createTransaction(@RequestBody Transaction transaction) {
        return transactionService.createTransaction(transaction);
    }

    @GetMapping("/user/{userId}")
    public List<Transaction> getTransactionsByUser(@PathVariable Long userId) {
        User user = new User();
        user.setId(userId);
        return transactionService.getTransactionsByUser(user);
    }

    @PutMapping("/edit/{id}")
    public ResponseEntity<Transaction> editTransaction(@PathVariable Long id,
            @RequestBody Transaction transactionData) {
        try {
            Transaction updated = transactionService.updateTransaction(id, transactionData);
            return ResponseEntity.ok(updated);
        } catch (RuntimeException e) {
            return ResponseEntity.notFound().build();
        }
    }

    @GetMapping("/category/{categoryId}")
    public List<Transaction> getTransactionsByCategory(@PathVariable Long categoryId) {
        Category category = new Category();
        category.setId(categoryId);
        return transactionService.getTransactionsByCategory(category);
    }

    @GetMapping("/type/{type}")
    public List<Transaction> getTransactionsByType(@PathVariable String type) {
        return transactionService.getTransactionsByType(type);
    }

    @GetMapping("/total/{userId}")
    public Double calculateTotal(@PathVariable Long userId) {
        User user = new User();
        user.setId(userId);
        return transactionService.calculateTotal(user);
    }

    @GetMapping("/total/{userId}/type/{type}")
    public Double calculateTotalByType(@PathVariable Long userId, @PathVariable String type) {
        User user = new User();
        user.setId(userId);
        return transactionService.calculateTotalByType(user, type);
    }

    @GetMapping("/total/{userId}/category/{categoryId}")
    public Double calculateTotalByCategory(@PathVariable Long userId, @PathVariable Long categoryId) {
        User user = new User();
        user.setId(userId);
        Category category = new Category();
        category.setId(categoryId);
        return transactionService.calculateTotalByCategory(user, category);
    }

    @GetMapping("/category/{categoryId}/type/{type}")
    public List<Transaction> getTransactionsByCategoryAndType(@PathVariable Long categoryId,
            @PathVariable String type) {
        Category category = new Category();
        category.setId(categoryId);
        return transactionService.getTransactionsByCategoryAndType(category, type);
    }

    @DeleteMapping("/delete/{id}")
    public void deleteTransaction(@PathVariable Long id) {
        transactionService.deleteTransaction(id);
    }

    @GetMapping("/filterDate")
    public List<Transaction> filterTransactionsByDate(@RequestParam Long userId, @RequestParam String date) {

        User user = new User();
        user.setId(userId);
        LocalDate localDate = LocalDate.parse(date);
        return transactionService.getTransactionsByUserAndDate(user, localDate);
    }

    @GetMapping("/filterCategory")
    public List<Transaction> filterTransactions(@RequestParam Long userId, @RequestParam Long categoryId) {

        User user = new User();
        user.setId(userId);

        Category cat = new Category();
        cat.setId(categoryId);

        return transactionService.getTransactionsByUserCategory(user, cat);

    }

    @GetMapping("/stats/{userId}")
    public ResponseEntity<List<MonthlyStatDTO>> getStats(@PathVariable Long userId) {
        List<MonthlyStatDTO> stats = transactionService.getMonthlyDashboardStats(userId);
        return ResponseEntity.ok(stats);
    }

    @GetMapping("/total/{userId}/{categoryId}/{type}")
    public ResponseEntity<Double> getTotalByCategoryAndType(
            @PathVariable Long userId,
            @PathVariable Integer categoryId,
            @PathVariable String type) {
        Double total = transactionService.getTotalByCategoryAndType(userId, categoryId, type);
        return ResponseEntity.ok(total);
    }

}
