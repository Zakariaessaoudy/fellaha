package com.fellah.backend.dto.response.admin;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

public record AdminProductListResponse(
        int page,
        int size,
        long totalElements,
        int totalPages,
        List<ProductItem> items
) {
    public record ProductItem(
            Long id,
            String name,
            String category,
            String farmer,
            BigDecimal price,
            String currency,
            Integer stock,
            String status,
            double rating
    ) {}

    public record ProductCreated(
            Long id,
            String name,
            String status,
            LocalDateTime createdAt
    ) {}

    public record ProductUpdated(
            Long id,
            String name,
            BigDecimal price,
            LocalDateTime updatedAt
    ) {}

    public record ProductStatusUpdated(
            Long id,
            String status,
            LocalDateTime updatedAt
    ) {}
}
