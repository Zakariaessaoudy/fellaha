package com.fellah.backend.dto.response.admin;

import java.time.LocalDateTime;
import java.util.List;

public record AdminOrderListResponse(
        int page,
        int size,
        long totalElements,
        int totalPages,
        List<OrderItem> items
) {
    public record OrderItem(
            String id,
            PartyRef client,
            PartyRef farmer,
            double amount,
            String currency,
            String status,
            LocalDateTime createdAt
    ) {}

    public record PartyRef(Long id, String name) {}
}
