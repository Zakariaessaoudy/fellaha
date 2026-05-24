package com.fellah.backend.controller;

import com.fellah.backend.dto.request.admin.AdminCategoryRequest;
import com.fellah.backend.dto.response.admin.AdminCategoryListResponse;
import com.fellah.backend.service.AdminCategoryService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/admin/categories")
@RequiredArgsConstructor
public class AdminCategoryController {

    private final AdminCategoryService adminCategoryService;

    @GetMapping
    public ResponseEntity<AdminCategoryListResponse> listCategories() {
        return ResponseEntity.ok(adminCategoryService.listCategories());
    }

    @PostMapping
    public ResponseEntity<?> createCategory(@RequestBody AdminCategoryRequest request) {
        try {
            return ResponseEntity.status(HttpStatus.CREATED).body(adminCategoryService.createCategory(request));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Map.of("error", e.getMessage()));
        } catch (IllegalStateException e) {
            return ResponseEntity.status(HttpStatus.CONFLICT).body(Map.of("error", e.getMessage()));
        }
    }

    @PutMapping("/{id}")
    public ResponseEntity<?> updateCategory(@PathVariable Long id, @RequestBody AdminCategoryRequest request) {
        try {
            return ResponseEntity.ok(adminCategoryService.updateCategory(id, request));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Map.of("error", e.getMessage()));
        }
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<?> deleteCategory(@PathVariable Long id) {
        try {
            adminCategoryService.deleteCategory(id);
            return ResponseEntity.ok(Map.of("message", "Category " + id + " deleted."));
        } catch (IllegalStateException e) {
            return ResponseEntity.status(422).body(Map.of("error", e.getMessage()));
        }
    }
}
