package com.fellah.backend.dto.request.admin;

import java.math.BigDecimal;

public record AdminProductRequest(
        String name,
        String description,
        Long categoryId,
        Long farmerId,
        BigDecimal price,
        String currency,
        Integer stock,
        String unit,
        String status
) {}
