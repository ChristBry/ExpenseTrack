package com.iuc.expensetrack.repository;

import com.iuc.expensetrack.entity.AlertBudget;
import com.iuc.expensetrack.entity.Budget;
import com.iuc.expensetrack.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import java.util.List;

@Repository
public interface AlertBudgetRepository extends JpaRepository<AlertBudget, Long> {

    // Récupérer toutes les alertes liées à un budget
    List<AlertBudget> findByBudget(Budget budget);

    // Récupérer les alertes d’un utilisateur
    @Query("SELECT a FROM AlertBudget a WHERE a.budget.user = :user")
    List<AlertBudget> findByUser(@Param("user") User user);

    // Notification : renvoyer les alertes dépassées
    @Query("SELECT a FROM AlertBudget a WHERE a.excesMontant > 0")
    List<AlertBudget> findExceededAlerts();

}
