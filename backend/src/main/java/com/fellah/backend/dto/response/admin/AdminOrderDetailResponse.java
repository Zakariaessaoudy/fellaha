package com.fellah.backend.dto.response.admin;

import java.time.LocalDateTime;
import java.util.List;

public record AdminOrderDetailResponse(
        String id,
        CustomerRef client,
        PartyRef farmer,
        List<OrderLine> items,
        double subtotal,
        double deliveryFee,
        double total,
        String currency,
        String status,
        String deliveryAddress,
        List<TimelineItem> timeline
) {
    public record CustomerRef(Long id, String name, String phone) {}
    public record PartyRef(Long id, String name) {}
    public record OrderLine(Long productId, String name, Integer qty, double unitPrice, double total) {}
    public record TimelineItem(String status, LocalDateTime at) {}
}
