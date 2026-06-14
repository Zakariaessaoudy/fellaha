package com.fellah.backend.dto.request;

import com.fellah.backend.model.enums.Role;
import jakarta.validation.constraints.*;

public record RegisterRequest(
    @NotBlank(message = "L'email est obligatoire")
    @Email(message = "Format d'email invalide")
    @Size(max = 150)
    String email,
    
    @NotBlank(message = "Le téléphone est obligatoire")
    @Pattern(regexp = "^\\+212[0-9]{9}$", message = "Format téléphone invalide. Exemple: +212612345678")
    String telephone,
    
    @NotBlank(message = "Le nom est obligatoire")
    @Size(min = 2, max = 100, message = "Le nom doit contenir entre 2 et 100 caractères")
    String nom,
    
    @NotBlank(message = "Le mot de passe est obligatoire")
    @Size(min = 6, message = "Le mot de passe doit contenir au moins 6 caractères")
    String password,
    
    @NotNull(message = "Le rôle est obligatoire")
    Role role
) {}