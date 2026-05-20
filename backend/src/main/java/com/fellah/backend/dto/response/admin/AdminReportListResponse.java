package com.fellah.backend.dto.response.admin;

import java.time.LocalDateTime;
import java.util.List;

public record AdminReportListResponse(
        int page,
        int size,
        long totalElements,
        int totalPages,
        List<ReportItem> items
) {
    public record ReportItem(
            Long id,
            String type,
            Long targetId,
            String targetName,
            ReporterRef reportedBy,
            String reason,
            String status,
            LocalDateTime createdAt
    ) {}

    public record ReporterRef(Long id, String name) {}

    public record ReportStatusUpdated(
            Long id,
            String status,
            LocalDateTime updatedAt
    ) {}
}
