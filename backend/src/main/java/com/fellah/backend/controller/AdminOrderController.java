package com.fellah.backend.controller;

import com.fellah.backend.dto.request.admin.AdminOrderStatusRequest;
import com.fellah.backend.dto.response.admin.AdminOrderDetailResponse;
import com.fellah.backend.dto.response.admin.AdminOrderListResponse;
import com.fellah.backend.dto.response.admin.AdminOrderStatsResponse;
import com.fellah.backend.service.AdminOrderService;
import lombok.RequiredArgsConstructor;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.util.Map;

@RestController
@RequestMapping("/api/admin/orders")
@RequiredArgsConstructor
public class AdminOrderController {

    private final AdminOrderService adminOrderService;

    @GetMapping
    public ResponseEntity<AdminOrderListResponse> listOrders(
            @RequestParam(defaultValue = "1") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(defaultValue = "") String status,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate dateFrom,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate dateTo) {
        if (size < 1 || size > 100) return ResponseEntity.badRequest().build();
        return ResponseEntity.ok(adminOrderService.listOrders(page, size, status, dateFrom, dateTo));
    }

    @GetMapping("/stats")
    public ResponseEntity<AdminOrderStatsResponse> getStats() {
        return ResponseEntity.ok(adminOrderService.getStats());
    }

    @GetMapping("/{id}")
    public ResponseEntity<AdminOrderDetailResponse> getOrder(@PathVariable String id) {
        return ResponseEntity.ok(adminOrderService.getOrder(id));
    }

    @PatchMapping("/{id}/status")
    public ResponseEntity<?> updateStatus(
            @PathVariable String id,
            @RequestBody AdminOrderStatusRequest request) {
        try {
            return ResponseEntity.ok(adminOrderService.updateStatus(id, request.status(), request.reason()));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Map.of("error", e.getMessage()));
        }
    }
}
