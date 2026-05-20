package com.fellah.backend.dto.response.admin;

import java.time.LocalDateTime;
import java.util.List;

/**
 * Réponse de GET /api/admin/users?page=&size=&search=&status=
 *
 * {
 *   "page": 1, "size": 20,
 *   "totalElements": 1247, "totalPages": 63,
 *   "items": [
 *     {
 *       "id": 101,
 *       "fullName": "Amine Benani",
 *       "email": "amine@gmail.com",
 *       "phone": "+212600000000",
 *       "role": "CLIENT",
 *       "status": "ACTIVE",
 *       "createdAt": "2026-04-22T08:00:00Z"
 *     }
 *   ]
 * }
 */
public record AdminUserListResponse(
        int            page,
        int            size,
        long           totalElements,
        int            totalPages,
        List<UserItem> items
) {

    public record UserItem(
            Long          id,
            String        fullName,
            String        email,
            String        phone,
            String        role,           // CLIENT | FELLAH | ADMIN
            String        status,         // ACTIVE | SUSPENDED
            LocalDateTime createdAt
    ) {}
}