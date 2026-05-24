package com.fellah.backend.dto.response.admin;

import java.time.LocalDateTime;
import java.util.List;

public record AdminLogListResponse(
        int page,
        int size,
        long totalElements,
        int totalPages,
        List<LogItem> items
) {
    public record LogItem(
            Long id,
            String action,
            ActorRef performedBy,
            String targetType,
            Long targetId,
            String detail,
            String ip,
            LocalDateTime createdAt
    ) {}

    public record ActorRef(Long id, String name) {}
}
