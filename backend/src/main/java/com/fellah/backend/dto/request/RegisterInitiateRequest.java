package com.fellah.backend.dto.request;

import com.fellah.backend.model.enums.Role;
import jakarta.validation.constraints.*;

public record RegisterInitiateRequest(
    @NotBlank @Email @Size(max = 150)    String email,
    @NotBlank @Pattern(regexp = "^\\+212[0-9]{9}$") String telephone,
    @NotBlank @Size(min = 2, max = 100)  String nom,
    @NotBlank @Size(min = 6)             String password,
    @NotNull                             Role role
) {}