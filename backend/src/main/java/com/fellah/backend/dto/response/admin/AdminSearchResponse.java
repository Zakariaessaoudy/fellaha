package com.fellah.backend.dto.response.admin;

import java.util.List;

public record AdminSearchResponse(
        String query,
        Results results,
        int totalHits
) {
    public record Results(
            List<UserHit> users,
            List<ProductHit> products,
            List<OrderHit> orders
    ) {}

    public record UserHit(Long id, String fullName, String email, String role) {}
    public record ProductHit(Long id, String name, String category, String status) {}
    public record OrderHit(String id, String clientName, double amount, String status) {}
}
