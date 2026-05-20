package com.fellah.backend.dto.response.admin;

import java.time.LocalDateTime;

/**
 * Réponse de PATCH /api/admin/users/{id}/status
 *
 * { "id": 101, "status": "SUSPENDED", "updatedAt": "2026-05-11T14:00:00Z" }
 */
public record AdminUpdateStatusResponse(
        Long          id,
        String        status,
        LocalDateTime updatedAt
) {}