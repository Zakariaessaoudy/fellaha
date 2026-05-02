package com.fellah.backend.controller;

import com.fellah.backend.dto.request.*;
import com.fellah.backend.dto.response.*;
import com.fellah.backend.service.ProduitService;
import jakarta.servlet.http.HttpServletRequest;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.List;

@RestController
@RequestMapping("/api/v1/produits")
@RequiredArgsConstructor
public class ProduitController {

    private final ProduitService produitService;

    // ─────────── CREATE ───────────

    @PostMapping(consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<ProduitResponseDTO> creer(
            @RequestPart("produit") ProduitRequestDTO dto,
            @RequestPart(value = "photos", required = false) List<MultipartFile> photos,
            HttpServletRequest request) throws IOException {
        Long fellahId = (Long) request.getAttribute("userId");
        return ResponseEntity.status(201).body(produitService.creer(dto, photos, fellahId));
    }

    @PostMapping(consumes = MediaType.APPLICATION_JSON_VALUE)
    public ResponseEntity<ProduitResponseDTO> creerSansPhotos(
            @RequestBody ProduitRequestDTO dto,
            HttpServletRequest request) throws IOException {
        Long fellahId = (Long) request.getAttribute("userId");
        return ResponseEntity.status(201).body(produitService.creer(dto, null, fellahId));
    }

    // ─────────── READ ───────────

    @GetMapping("/{id}")
    public ResponseEntity<ProduitResponseDTO> getById(@PathVariable Long id) {
        return ResponseEntity.ok(produitService.getById(id));
    }

    // Tous les produits actifs (paginé)
    @GetMapping
    public ResponseEntity<Page<ProduitResponseDTO>> lister(Pageable pageable) {
        return ResponseEntity.ok(produitService.listerActifs(pageable));
    }

    // Par catégorie
    @GetMapping("/categorie/{categorieId}")
    public ResponseEntity<Page<ProduitResponseDTO>> parCategorie(
            @PathVariable Long categorieId,
            Pageable pageable) {
        return ResponseEntity.ok(produitService.listerParCategorie(categorieId, pageable));
    }

    // Par fellah (mes produits)
    @GetMapping("/mes-produits")
    public ResponseEntity<Page<ProduitResponseDTO>> mesProduits(
            HttpServletRequest request,
            Pageable pageable) {
        Long fellahId = (Long) request.getAttribute("userId");
        return ResponseEntity.ok(produitService.listerParFellah(fellahId, pageable));
    }

    // Par fellah ID (profil public)
    @GetMapping("/fellah/{fellahId}")
    public ResponseEntity<Page<ProduitResponseDTO>> parFellah(
            @PathVariable Long fellahId,
            Pageable pageable) {
        return ResponseEntity.ok(produitService.listerParFellah(fellahId, pageable));
    }

    // Par statut (admin)
    @GetMapping("/statut/{statut}")
    public ResponseEntity<Page<ProduitResponseDTO>> parStatut(
            @PathVariable String statut,
            Pageable pageable) {
        return ResponseEntity.ok(produitService.listerParStatut(statut, pageable));
    }

    // Recherche par nom
@GetMapping("/recherche")
public ResponseEntity<Page<ProduitResponseDTO>> rechercher(
        @RequestParam(required = false) String nom,
        @RequestParam(required = false) Long categorieId,
        @RequestParam(required = false) Double prixMin,
        @RequestParam(required = false) Double prixMax,
        @RequestParam(required = false) String localisation,
        Pageable pageable) {
    return ResponseEntity.ok(
        produitService.rechercher(nom, categorieId, prixMin, prixMax, localisation, pageable)
    );
}

    // ─────────── UPDATE ───────────

    @PutMapping(value = "/{id}", consumes = MediaType.APPLICATION_JSON_VALUE)
    public ResponseEntity<ProduitResponseDTO> modifier(
            @PathVariable Long id,
            @RequestBody ProduitRequestDTO dto,
            HttpServletRequest request) {
        Long fellahId = (Long) request.getAttribute("userId");
        return ResponseEntity.ok(produitService.modifier(id, dto, fellahId));
    }

    // Changer le statut (suspendre/activer)
    @PatchMapping("/{id}/statut")
    public ResponseEntity<ProduitResponseDTO> changerStatut(
            @PathVariable Long id,
            @RequestParam String statut,
            HttpServletRequest request) {
        Long fellahId = (Long) request.getAttribute("userId");
        return ResponseEntity.ok(produitService.changerStatut(id, statut, fellahId));
    }

    // ─────────── DELETE ───────────

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> supprimer(
            @PathVariable Long id,
            HttpServletRequest request) {
        Long fellahId = (Long) request.getAttribute("userId");
        produitService.supprimer(id, fellahId);
        return ResponseEntity.noContent().build();
    }
}