package com.iuc.expensetrack.repository;

import com.iuc.expensetrack.entity.Category;
import com.iuc.expensetrack.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;

@Repository
public interface CategoryRepository extends JpaRepository<Category, Long> {

    // Trouver une catégorie par nom
    Category findByName(String name);

    // Lister toutes les catégories d’un utilisateur
    List<Category> findByUser(User user);

    // Récupérer les informations d’une catégorie par son ID
    Category findById(long id);
}

