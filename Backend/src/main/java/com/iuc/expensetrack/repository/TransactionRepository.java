package com.iuc.expensetrack.repository;

import com.iuc.expensetrack.entity.Transaction;
import com.iuc.expensetrack.entity.User;
import com.iuc.expensetrack.dto.MonthlyStatDTO;
import com.iuc.expensetrack.entity.Category;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDateTime;
import java.util.Date;
import java.util.List;

@Repository
public interface TransactionRepository extends JpaRepository<Transaction, Long> {

    // Récupérer toutes les transactions d’un utilisateur
    List<Transaction> findByUser(User user);

    // Récupérer toutes les transactions d’une catégorie
    List<Transaction> findByCategory(Category category);

    // Récupérer toutes les transactions par type
    List<Transaction> findByType(String type);

    // Récupérer toutes les transactions par catégorie ET type
    List<Transaction> findByCategoryAndType(Category category, String type);

    // Calculer le total des transactions d’un utilisateur
    @Query("SELECT SUM(t.montant) FROM Transaction t WHERE t.user = :user")
    Double calculateTotalByUser(@Param("user") User user);

    // Calculer le total des transactions d’un utilisateur par type
    @Query("SELECT SUM(t.montant) FROM Transaction t WHERE t.user = :user AND t.type = :type")
    Double calculateTotalByUserAndType(@Param("user") User user, @Param("type") String type);

    // Calculer le total des transactions d’un utilisateur par catégorie
    @Query("SELECT SUM(t.montant) FROM Transaction t WHERE t.user = :user AND t.category = :category")
    Double calculateTotalByUserAndCategory(@Param("user") User user, @Param("category") Category category);

    // Filtrer par mois
    @Query("SELECT t FROM Transaction t WHERE FUNCTION('MONTH', t.date) = :month AND t.user = :user")
    List<Transaction> findByMonth(@Param("month") int month, @Param("user") User user);

    // Filtrer par utilisateur, catégorie et date
    List<Transaction> findByUserAndCategory(User user, Category category);

    // Filtrer par utilisateur et date uniquement
    List<Transaction> findByUserAndDateBetween(User user, LocalDateTime start, LocalDateTime end);

    @Query("SELECT SUM(t.montant) FROM Transaction t WHERE t.user.id = :userId AND t.category.id = :categoryId AND t.type = :type")
    Double sumByUserIdAndCategoryIdAndType(
            @Param("userId") Long userId,
            @Param("categoryId") Integer categoryId,
            @Param("type") String type);

    @Query("SELECT new com.iuc.expensetrack.dto.MonthlyStatDTO(" +
            "CAST(DATE_FORMAT(t.date, '%b') AS string), " + // Force le String
            "CAST(SUM(CASE WHEN t.type = 'CREDIT' THEN t.montant ELSE 0 END) AS double), " + // Force le Double
            "CAST(SUM(CASE WHEN t.type = 'DEBIT' THEN t.montant ELSE 0 END) AS double)) " + // Force le Double
            "FROM Transaction t WHERE t.user.id = :userId " +
            "AND t.date >= :startDate " +
            "GROUP BY DATE_FORMAT(t.date, '%Y-%m'), DATE_FORMAT(t.date, '%b') " +
            "ORDER BY DATE_FORMAT(t.date, '%Y-%m') ASC")
    List<MonthlyStatDTO> getMonthlyStats(@Param("userId") Long userId, @Param("startDate") Date startDate);
}
