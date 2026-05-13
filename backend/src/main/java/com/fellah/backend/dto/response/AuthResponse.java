package com.fellah.backend.dto.response;

import com.fellah.backend.model.enums.Role;


public record AuthResponse(
    String token,
    Long userId,
    String email,
    String nom,
    String telephone,
    Role role,
    String message
) {
    // Constructeur simplifié pour le login
    public AuthResponse(String token, Long userId, String email, String nom, String telephone, Role role) {
        this(token, userId, email, nom, telephone, role, "Authentification réussie");
    }
    
    // Constructeur pour l'inscription
    public AuthResponse(String token, Long userId, String email, String nom, Role role) {
        this(token, userId, email, nom, null, role, "Inscription réussie");
    }
}