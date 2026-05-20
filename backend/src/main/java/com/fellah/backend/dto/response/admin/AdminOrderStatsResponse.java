package com.fellah.backend.dto.response.admin;

import java.util.Map;

public record AdminOrderStatsResponse(
        long totalOrders,
        Map<String, Long> byStatus,
        double totalRevenue,
        String currency,
        double averageOrderValue
) {}
