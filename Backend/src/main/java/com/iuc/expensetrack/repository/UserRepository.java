package com.iuc.expensetrack.repository;

import com.iuc.expensetrack.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.Optional;

@Repository
public interface UserRepository extends JpaRepository<User, Long> {

    // Login
    Optional<User> findByEmailAndPassword(String email, String password);

    // Register : déjà couvert par save() de JpaRepository
    // UpdateProfile : déjà couvert par save() de JpaRepository

}

