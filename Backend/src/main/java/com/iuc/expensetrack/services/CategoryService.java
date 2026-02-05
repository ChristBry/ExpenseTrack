package com.iuc.expensetrack.services;

import com.iuc.expensetrack.entity.Category;
import com.iuc.expensetrack.entity.User;
import com.iuc.expensetrack.repository.CategoryRepository;
import jakarta.transaction.Transactional;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import java.util.List;

@Service
public class CategoryService {

    @Autowired
    private CategoryRepository categoryRepository;

    // AddCategory
    public Category addCategory(Category category) {
        return categoryRepository.save(category);
    }

    // UpdateCategory
    @Transactional
    public Category editCategory(Long id, String newName) {
        return categoryRepository.findById(id).map(existingCategory -> {
            existingCategory.setName(newName);
            return categoryRepository.save(existingCategory);
        }).orElseThrow(() -> new RuntimeException("Catégorie introuvable avec l'id : " + id));
    }

    // DeleteCategory
    public void deleteCategory(Category category) {
        categoryRepository.delete(category);
    }

    // DeleteCategoryById
    public List<Category> getCategoriesByUser(User user) {
        return categoryRepository.findByUser(user);
    }

    // GetCategoryById
    public Category getCategoryById(long id) {
        return categoryRepository.findById(id);
    }
}
