package com.iuc.expensetrack.repository;

import com.iuc.expensetrack.entity.Budget;
import com.iuc.expensetrack.entity.Category;
import com.iuc.expensetrack.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import java.util.List;

@Repository
public interface BudgetRepository extends JpaRepository<Budget, Long> {

       // Récupérer les budgets d’un utilisateur
       List<Budget> findByUser(User user);

       // Récupérer les budgets par catégorie
       List<Budget> findByCategory(Category category);

       @Query("SELECT SUM(t.montant) FROM Transaction t " +
                     "WHERE t.category = :category " +
                     "AND t.user = :user " +
                     "AND t.type = 'DEBIT' " +
                     "AND FUNCTION('MONTH', t.date) = FUNCTION('MONTH', :mois) " +
                     "AND FUNCTION('YEAR', t.date) = FUNCTION('YEAR', :mois)")
       Double getConsommationByBudget(
                     @Param("user") User user,
                     @Param("category") Category category,
                     @Param("mois") java.util.Date mois);
}
