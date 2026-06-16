package com.fellah.backend.controller;

import com.fellah.backend.service.DemoDataService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestAttribute;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.time.Instant;
import java.util.LinkedHashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/debug")
@RequiredArgsConstructor
public class DebugController {

    private final DemoDataService demoDataService;

    @GetMapping("/me")
    public ResponseEntity<Map<String, Object>> me(
            @RequestAttribute("userId") Long userId,
            @RequestAttribute("userEmail") String userEmail,
            @RequestAttribute("userRole") String userRole
    ) {
        Map<String, Object> body = new LinkedHashMap<>();
        body.put("authenticated", true);
        body.put("userId", userId);
        body.put("email", userEmail);
        body.put("role", userRole);
        body.put("timestamp", Instant.now());
        return ResponseEntity.ok(body);
    }

    @PostMapping("/seed")
    public ResponseEntity<Map<String, Object>> seed() {
        Map<String, Object> body = new LinkedHashMap<>();
        body.put("status", "SEEDED");
        body.put("timestamp", Instant.now());
        body.put("data", demoDataService.seed());
        return ResponseEntity.ok(body);
    }
}
