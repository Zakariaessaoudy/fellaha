package com.fellah.backend.dto.request.admin;

public record AdminCategoryRequest(
        String name,
        String slug,
        String description
) {}
