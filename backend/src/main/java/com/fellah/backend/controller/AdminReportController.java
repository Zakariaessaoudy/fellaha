package com.fellah.backend.controller;

import com.fellah.backend.dto.request.admin.AdminReportStatusRequest;
import com.fellah.backend.dto.response.admin.AdminReportListResponse;
import com.fellah.backend.service.AdminReportService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/admin/reports")
@RequiredArgsConstructor
public class AdminReportController {

    private final AdminReportService adminReportService;

    @GetMapping
    public ResponseEntity<AdminReportListResponse> listReports(
            @RequestParam(defaultValue = "1") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(defaultValue = "") String status,
            @RequestParam(defaultValue = "") String type) {
        if (size < 1 || size > 100) return ResponseEntity.badRequest().build();
        return ResponseEntity.ok(adminReportService.listReports(page, size, status, type));
    }

    @GetMapping("/{id}")
    public ResponseEntity<?> getReport(@PathVariable Long id) {
        return ResponseEntity.ok(adminReportService.getReport(id));
    }

    @PatchMapping("/{id}/status")
    public ResponseEntity<?> updateStatus(
            @PathVariable Long id,
            @RequestBody AdminReportStatusRequest request) {
        try {
            return ResponseEntity.ok(adminReportService.updateStatus(id, request.status()));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Map.of("error", e.getMessage()));
        }
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Map<String, String>> deleteReport(@PathVariable Long id) {
        adminReportService.deleteReport(id);
        return ResponseEntity.ok(Map.of("message", "Report " + id + " deleted."));
    }
}
