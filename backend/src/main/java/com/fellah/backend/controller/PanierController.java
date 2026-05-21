package com.fellah.backend.controller;

import com.fellah.backend.dto.request.LignePanierRequestDTO;
import com.fellah.backend.dto.response.PanierResponseDTO;
import com.fellah.backend.service.PanierService;
import jakarta.servlet.http.HttpServletRequest;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/client/panier")
@RequiredArgsConstructor
public class PanierController {

    private final PanierService panierService;

    @GetMapping
    public ResponseEntity<PanierResponseDTO> getMonPanier(HttpServletRequest request) {
        Long clientId = (Long) request.getAttribute("userId");
        return ResponseEntity.ok(panierService.getOuCreerPanier(clientId));
    }

    @PostMapping("/ajouter")
    public ResponseEntity<PanierResponseDTO> ajouterProduit(
            @RequestBody LignePanierRequestDTO dto,
            HttpServletRequest request) {
        Long clientId = (Long) request.getAttribute("userId");
        return ResponseEntity.ok(panierService.ajouterProduit(clientId, dto));
    }

    // ✅ Modifier quantité
    @PatchMapping("/produits/{produitId}/quantite")
    public ResponseEntity<PanierResponseDTO> modifierQuantite(
            @PathVariable Long produitId,
            @RequestParam Integer quantite,
            HttpServletRequest request) {
        Long clientId = (Long) request.getAttribute("userId");
        return ResponseEntity.ok(panierService.modifierQuantite(clientId, produitId, quantite));
    }

    @DeleteMapping("/produits/{produitId}")
    public ResponseEntity<PanierResponseDTO> supprimerProduit(
            @PathVariable Long produitId,
            HttpServletRequest request) {
        Long clientId = (Long) request.getAttribute("userId");
        return ResponseEntity.ok(panierService.supprimerProduit(clientId, produitId));
    }

    @DeleteMapping("/vider")
    public ResponseEntity<Void> viderPanier(HttpServletRequest request) {
        Long clientId = (Long) request.getAttribute("userId");
        panierService.viderPanier(clientId);
        return ResponseEntity.noContent().build();
    }
}