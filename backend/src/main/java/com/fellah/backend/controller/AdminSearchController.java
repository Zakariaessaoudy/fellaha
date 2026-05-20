package com.fellah.backend.controller;

import com.fellah.backend.dto.response.admin.AdminSearchResponse;
import com.fellah.backend.service.AdminSearchService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/admin/search")
@RequiredArgsConstructor
public class AdminSearchController {

    private final AdminSearchService adminSearchService;

    @GetMapping
    public ResponseEntity<AdminSearchResponse> search(@RequestParam(name = "q", defaultValue = "") String query) {
        return ResponseEntity.ok(adminSearchService.search(query));
    }
}
