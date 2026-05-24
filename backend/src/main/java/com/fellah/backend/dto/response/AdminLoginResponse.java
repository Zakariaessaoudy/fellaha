package com.fellah.backend.dto.response;

/**
 * Réponse de POST /api/auth/login (admin dashboard)
 *
 * Exemple :
 * {
 *   "accessToken":  "eyJ...",
 *   "refreshToken": "eyJ...",
 *   "tokenType":    "Bearer",
 *   "expiresIn":    3600,
 *   "user": {
 *     "id": 1,
 *     "fullName": "Admin FELlah",
 *     "email": "admin@fellah.com",
 *     "role": "ADMIN",
 *     "avatarUrl": "https://..."
 *   }
 * }
 */
public record AdminLoginResponse(
        String accessToken,
        String refreshToken,
        String tokenType,
        long expiresIn,
        UserInfo user
) {

    /** Sous-objet imbriqué "user" */
    public record UserInfo(
            Long   id,
            String fullName,
            String email,
            String role,
            String avatarUrl
    ) {}
}