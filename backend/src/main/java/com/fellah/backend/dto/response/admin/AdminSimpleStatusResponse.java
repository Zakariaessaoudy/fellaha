package com.fellah.backend.dto.response.admin;

import java.time.LocalDateTime;

public record AdminSimpleStatusResponse(
        String id,
        String status,
        LocalDateTime updatedAt
) {}
