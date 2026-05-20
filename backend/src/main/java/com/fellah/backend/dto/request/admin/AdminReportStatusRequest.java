package com.fellah.backend.dto.request.admin;

public record AdminReportStatusRequest(
        String status,
        String adminNote
) {}
