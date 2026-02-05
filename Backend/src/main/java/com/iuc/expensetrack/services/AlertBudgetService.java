package com.iuc.expensetrack.services;

import com.iuc.expensetrack.entity.AlertBudget;
import com.iuc.expensetrack.entity.Budget;
import com.iuc.expensetrack.entity.User;
import com.iuc.expensetrack.repository.AlertBudgetRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import java.util.List;

@Service
public class AlertBudgetService {

    @Autowired
    private AlertBudgetRepository alertBudgetRepository;

    // Create Alert
    public AlertBudget createAlert(AlertBudget alertBudget) {
        return alertBudgetRepository.save(alertBudget);
    }

    // Get Alerts by Budget
    public List<AlertBudget> getAlertsByBudget(Budget budget) {
        return alertBudgetRepository.findByBudget(budget);
    }

    // Get Alerts by User
    public List<AlertBudget> getAlertsByUser(User user) {
        return alertBudgetRepository.findByUser(user);
    }

    // Get Exceeded Alerts
    public List<AlertBudget> getExceededAlerts() {
        return alertBudgetRepository.findExceededAlerts();
    }
}

