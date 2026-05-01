package com.fellah.backend.Controllers;

import java.util.List;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;   // ← remplace tout

import com.fellah.backend.service.CategorieService;
import com.fellah.backend.DTOs.CategorieRequestDTO;
import com.fellah.backend.DTOs.CategorieResponseDTO;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;

@RestController
@RequestMapping("/api/v1/categories")
@RequiredArgsConstructor
public class CategorieController {

    private final CategorieService categorieService;

    @PostMapping
    public ResponseEntity<CategorieResponseDTO> creer(
            @Valid @RequestBody CategorieRequestDTO dto) {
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
            @Valid @RequestBody CategorieRequestDTO dto) {
        return ResponseEntity.ok(categorieService.modifier(id, dto));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> supprimer(@PathVariable Long id) {
        categorieService.supprimer(id);
        return ResponseEntity.noContent().build();
    }
}