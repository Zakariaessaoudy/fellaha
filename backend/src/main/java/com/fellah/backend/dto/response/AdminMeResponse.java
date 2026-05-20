package com.fellah.backend.dto.response;

import java.util.List;

/**
 * Réponse de GET /api/auth/me
 *
 * Exemple :
 * {
 *   "id": 1,
 *   "fullName": "Admin FELlah",
 *   "email": "admin@fellah.com",
 *   "role": "ADMIN",
 *   "jobTitle": "Gestion du Terroir",
 *   "avatarUrl": "https://...",
 *   "permissions": ["dashboard.read", "users.read", ...]
 * }
 */
public record AdminMeResponse(
        Long         id,
        String       fullName,
        String       email,
        String       role,
        String       jobTitle,
        String       avatarUrl,
        List<String> permissions
) {}