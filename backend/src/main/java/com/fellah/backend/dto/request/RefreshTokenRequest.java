package com.fellah.backend.dto.request;

import jakarta.validation.constraints.NotBlank;

/**
 * Corps de la requête POST /api/auth/refresh
 */
public record RefreshTokenRequest(

        @NotBlank(message = "Le refresh token est obligatoire")
        String refreshToken

) {}