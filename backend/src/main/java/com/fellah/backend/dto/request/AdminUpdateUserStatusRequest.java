package com.fellah.backend.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;

/**
 * Corps de la requête PATCH /api/admin/users/{id}/status
 *
 * {
 *   "status": "SUSPENDED",
 *   "reason": "Comportement inapproprié"
 * }
 */
public record AdminUpdateUserStatusRequest(

        @NotBlank(message = "Le statut est obligatoire")
        @Pattern(
            regexp = "ACTIVE|SUSPENDED",
            message = "Le statut doit être ACTIVE ou SUSPENDED"
        )
        String status,

        String reason   // motif facultatif (requis pour SUSPENDED, conseillé)

) {}