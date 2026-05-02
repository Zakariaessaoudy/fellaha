package com.fellah.backend.controller;

import com.fellah.backend.dto.request.*;
import com.fellah.backend.dto.response.*;
import com.fellah.backend.service.CategorieService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/categories")
@RequiredArgsConstructor
public class CategorieController {

    private final CategorieService categorieService;

    @PostMapping
    public ResponseEntity<CategorieResponseDTO> creer(@RequestBody CategorieRequestDTO dto) {
        return ResponseEntity.status(201).body(categorieService.creer(dto));
    }

    @GetMapping
    public ResponseEntity<List<CategorieResponseDTO>> lister() {
        return ResponseEntity.ok(categorieService.listerToutes());
    }

    @GetMapping("/{id}")
    public ResponseEntity<CategorieResponseDTO> getById(@PathVariable Long id) {
        return ResponseEntity.ok(categorieService.getById(id));
    }

    @PutMapping("/{id}")
    public ResponseEntity<CategorieResponseDTO> modifier(
            @PathVariable Long id,
            @RequestBody CategorieRequestDTO dto) {
        return ResponseEntity.ok(categorieService.modifier(id, dto));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> supprimer(@PathVariable Long id) {
        categorieService.supprimer(id);
        return ResponseEntity.noContent().build();
    }
}