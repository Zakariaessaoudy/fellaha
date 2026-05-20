package com.fellah.backend.dto.response.admin;

import java.time.LocalDateTime;

/**
 * Réponse de GET /api/admin/users/{id} — profil complet avec stats commandes.
 *
 * {
 *   "id": 101,
 *   "fullName": "Amine Benani",
 *   "email": "amine@gmail.com",
 *   "phone": "+212600000000",
 *   "role": "CLIENT",
 *   "status": "ACTIVE",
 *   "address": "12 Rue des Oliviers, Marrakech",
 *   "totalOrders": 8,
 *   "totalSpent": 4320,
 *   "createdAt": "2026-04-22T08:00:00Z"
 * }
 */
public record AdminUserDetailResponse(
        Long          id,
        String        fullName,
        String        email,
        String        phone,
        String        role,            // CLIENT | FELLAH | ADMIN
        String        status,          // ACTIVE | SUSPENDED
        String        address,         // localisation de l'utilisateur
        String        photoUrl,
        String        description,
        long          totalOrders,     // nombre total de commandes passées (client)
        double        totalSpent,      // montant total dépensé en MAD (client)
        LocalDateTime createdAt
) {}