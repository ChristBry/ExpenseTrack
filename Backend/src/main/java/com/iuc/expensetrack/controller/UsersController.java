package com.iuc.expensetrack.controller;

import com.iuc.expensetrack.entity.User;
import com.iuc.expensetrack.services.UserService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;
import java.util.Optional;

@RestController
@CrossOrigin(origins = "*")
@RequestMapping("/api/users")
public class UsersController {

    @Autowired
    private UserService usersService;
    
    @PostMapping("/register")
    public User register(@RequestBody User user) {
        return usersService.register(user);
    }

    @PostMapping("/login")
    public Optional<User> login(@RequestParam String email, @RequestParam String password) {
        return usersService.login(email, password);
    }

    @PutMapping("/update")
    public User updateProfile(@RequestBody User user) {
        return usersService.updateProfile(user);
    }

}

