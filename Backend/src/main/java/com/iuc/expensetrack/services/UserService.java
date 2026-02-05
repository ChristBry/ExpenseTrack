package com.iuc.expensetrack.services;

import com.iuc.expensetrack.entity.User;
import com.iuc.expensetrack.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import java.util.Optional;

@Service
public class UserService {

    @Autowired
    private UserRepository usersRepository;

    // Register
    public User register(User user) {
        return usersRepository.save(user);
    }

    // Login
    public Optional<User> login(String email, String password) {
        return usersRepository.findByEmailAndPassword(email, password);
    }

    // Update Profile
    public User updateProfile(User user) {
        return usersRepository.save(user);
    }

}

