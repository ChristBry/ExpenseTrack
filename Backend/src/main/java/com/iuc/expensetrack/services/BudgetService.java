package com.iuc.expensetrack.services;

import com.iuc.expensetrack.entity.Budget;
import com.iuc.expensetrack.entity.Category;
import com.iuc.expensetrack.entity.User;
import jakarta.transaction.Transactional;
import com.iuc.expensetrack.repository.BudgetRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import java.util.List;

@Service
public class BudgetService {

    @Autowired
    private BudgetRepository budgetRepository;

    // Create Budget
    public Budget createBudget(Budget budget) {
        return budgetRepository.save(budget);
    }

    // Get Budgets by User
    public List<Budget> getBudgetsByUser(User user) {
        return budgetRepository.findByUser(user);
    }

    // Get Budgets by Category
    public List<Budget> getBudgetsByCategory(Category category) {
        return budgetRepository.findByCategory(category);
    }

    @Transactional
    public Budget updateBudget(Long id, Budget updatedData) {
        return budgetRepository.findById(id).map(existingBudget -> {
            existingBudget.setMontantLimit(updatedData.getMontantLimit());
            existingBudget.setMois(updatedData.getMois());
            existingBudget.setCategory(updatedData.getCategory());
            return budgetRepository.save(existingBudget);
        }).orElseThrow(() -> new RuntimeException("Budget introuvable avec l'id : " + id));
    }

    public void deleteBudget(Long id) {
        budgetRepository.deleteById(id);
    }

   public List<Budget> getBudgetsWithProgress(Long userId) {
        User user = new User();
        user.setId(userId);
        
        List<Budget> budgets = budgetRepository.findByUser(user);
        
        for (Budget budget : budgets) {
            Double totalDepense = budgetRepository.getConsommationByBudget(
                user, 
                budget.getCategory(), 
                budget.getMois()
            );
            
            budget.setConsommation(totalDepense != null ? totalDepense : 0.0);
        }
        
        return budgets;
    }

}

