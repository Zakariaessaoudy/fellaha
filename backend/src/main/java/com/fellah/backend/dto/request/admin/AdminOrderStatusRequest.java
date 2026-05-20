package com.fellah.backend.dto.request.admin;

public record AdminOrderStatusRequest(
        String status,
        String reason
) {}
