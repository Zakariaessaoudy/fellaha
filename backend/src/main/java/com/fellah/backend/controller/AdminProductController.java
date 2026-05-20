package com.fellah.backend.controller;

import com.fellah.backend.dto.request.admin.AdminProductRequest;
import com.fellah.backend.dto.request.admin.AdminProductStatusRequest;
import com.fellah.backend.dto.response.admin.AdminProductListResponse;
import com.fellah.backend.service.AdminProductService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/admin/products")
@RequiredArgsConstructor
public class AdminProductController {

    private final AdminProductService adminProductService;

    @GetMapping
    public ResponseEntity<AdminProductListResponse> listProducts(
            @RequestParam(defaultValue = "1") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(defaultValue = "") String search,
            @RequestParam(required = false, name = "category") Long categoryId,
            @RequestParam(defaultValue = "") String status) {
        if (size < 1 || size > 100) return ResponseEntity.badRequest().build();
        return ResponseEntity.ok(adminProductService.listProducts(page, size, search, categoryId, status));
    }

    @PostMapping(consumes = MediaType.APPLICATION_JSON_VALUE)
    public ResponseEntity<?> createProduct(@RequestBody AdminProductRequest request) {
        try {
            return ResponseEntity.status(HttpStatus.CREATED)
                    .body(adminProductService.createProduct(request, null));
        } catch (IOException e) {
            return ResponseEntity.status(HttpStatus.BAD_GATEWAY).body(Map.of("error", e.getMessage()));
        } catch (IllegalArgumentException | IllegalStateException e) {
            return ResponseEntity.badRequest().body(Map.of("error", e.getMessage()));
        }
    }

    @PostMapping(consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<?> createProductMultipart(
            @RequestPart("product") AdminProductRequest request,
            @RequestPart(value = "images", required = false) List<MultipartFile> images) {
        try {
            return ResponseEntity.status(HttpStatus.CREATED)
                    .body(adminProductService.createProduct(request, images));
        } catch (IOException e) {
            return ResponseEntity.status(HttpStatus.BAD_GATEWAY).body(Map.of("error", e.getMessage()));
        } catch (IllegalArgumentException | IllegalStateException e) {
            return ResponseEntity.badRequest().body(Map.of("error", e.getMessage()));
        }
    }

    @PutMapping("/{id}")
    public ResponseEntity<?> updateProduct(@PathVariable Long id, @RequestBody AdminProductRequest request) {
        try {
            return ResponseEntity.ok(adminProductService.updateProduct(id, request));
        } catch (IllegalArgumentException | IllegalStateException e) {
            return ResponseEntity.badRequest().body(Map.of("error", e.getMessage()));
        }
    }

    @PatchMapping("/{id}/status")
    public ResponseEntity<?> updateStatus(
            @PathVariable Long id,
            @RequestBody AdminProductStatusRequest request) {
        try {
            return ResponseEntity.ok(adminProductService.updateStatus(id, request.status()));
        } catch (IllegalArgumentException | IllegalStateException e) {
            return ResponseEntity.badRequest().body(Map.of("error", e.getMessage()));
        }
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Map<String, String>> deleteProduct(@PathVariable Long id) {
        adminProductService.softDelete(id);
        return ResponseEntity.ok(Map.of("message", "Product " + id + " deleted successfully."));
    }
}
