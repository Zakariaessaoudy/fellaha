package com.fellah.backend.dto.response.admin;

import java.time.LocalDateTime;
import java.util.List;

public record AdminCategoryListResponse(
        List<CategoryItem> items
) {
    public record CategoryItem(
            Long id,
            String name,
            String slug,
            Long productCount
    ) {}

    public record CategoryCreated(
            Long id,
            String name,
            String slug,
            Long productCount,
            LocalDateTime createdAt
    ) {}

    public record CategoryUpdated(
            Long id,
            String name,
            LocalDateTime updatedAt
    ) {}
}
