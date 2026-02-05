package com.iuc.expensetrack.controller;

import com.iuc.expensetrack.entity.AlertBudget;
import com.iuc.expensetrack.entity.Budget;
import com.iuc.expensetrack.entity.User;
import com.iuc.expensetrack.services.AlertBudgetService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@CrossOrigin(origins = "*")
@RequestMapping("/api/alerts")
public class AlertBudgetController {

    @Autowired
    private AlertBudgetService alertBudgetService;

    @PostMapping("/create")
    public AlertBudget createAlert(@RequestBody AlertBudget alertBudget) {
        return alertBudgetService.createAlert(alertBudget);
    }

    @GetMapping("/budget/{budgetId}")
    public List<AlertBudget> getAlertsByBudget(@PathVariable Long budgetId) {
        Budget budget = new Budget();
        budget.setId(budgetId);
        return alertBudgetService.getAlertsByBudget(budget);
    }

    @GetMapping("/user/{userId}")
    public List<AlertBudget> getAlertsByUser(@PathVariable Long userId) {
        User user = new User();
        user.setId(userId);
        return alertBudgetService.getAlertsByUser(user);
    }

    @GetMapping("/exceeded")
    public List<AlertBudget> getExceededAlerts() {
        return alertBudgetService.getExceededAlerts();
    }
}

