package com.fellah.backend.controller;

import com.fellah.backend.dto.request.CommandeRequestDTO;
import com.fellah.backend.dto.request.RefusCommandeRequestDTO;
import com.fellah.backend.dto.response.CommandeResponseDTO;
import com.fellah.backend.service.CommandeService;
import jakarta.servlet.http.HttpServletRequest;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/commandes")
@RequiredArgsConstructor
public class CommandeController {

    private final CommandeService commandeService;


    @PostMapping
    public ResponseEntity<CommandeResponseDTO> passer(
            @RequestBody CommandeRequestDTO dto,
            HttpServletRequest request) {
        Long clientId = (Long) request.getAttribute("userId");
        return ResponseEntity.status(201)
                .body(commandeService.creerDepuisPanier(clientId, dto));
    }

    // Mes commandes
    @GetMapping("/mes-commandes")
    public ResponseEntity<Page<CommandeResponseDTO>> mesCommandes(
            HttpServletRequest request,
            Pageable pageable) {
        Long clientId = (Long) request.getAttribute("userId");
        return ResponseEntity.ok(commandeService.mesCommandesClient(clientId, pageable));
    }

    // Annuler
    @PatchMapping("/{id}/annuler")
    public ResponseEntity<CommandeResponseDTO> annuler(
            @PathVariable Long id,
            HttpServletRequest request) {
        Long clientId = (Long) request.getAttribute("userId");
        return ResponseEntity.ok(commandeService.annuler(id, clientId));
    }

    // ─── FELLAH ───

    // Commandes reçues
    @GetMapping("/recues")
    public ResponseEntity<Page<CommandeResponseDTO>> recues(
            HttpServletRequest request,
            Pageable pageable) {
        Long fellahId = (Long) request.getAttribute("userId");
        return ResponseEntity.ok(commandeService.commandesRecues(fellahId, pageable));
    }

    // Accepter
    @PatchMapping("/{id}/accepter")
    public ResponseEntity<CommandeResponseDTO> accepter(
            @PathVariable Long id,
            HttpServletRequest request) {
        Long fellahId = (Long) request.getAttribute("userId");
        return ResponseEntity.ok(commandeService.accepter(id, fellahId));
    }

    // Refuser
    @PatchMapping("/{id}/refuser")
    public ResponseEntity<CommandeResponseDTO> refuser(
            @PathVariable Long id,
            @RequestBody RefusCommandeRequestDTO dto,
            HttpServletRequest request) {
        Long fellahId = (Long) request.getAttribute("userId");
        return ResponseEntity.ok(commandeService.refuser(id, fellahId, dto.getMotifRefus()));
    }

    // Expédier
    @PatchMapping("/{id}/expedier")
    public ResponseEntity<CommandeResponseDTO> expedier(
            @PathVariable Long id,
            HttpServletRequest request) {
        Long fellahId = (Long) request.getAttribute("userId");
        return ResponseEntity.ok(commandeService.expedier(id, fellahId));
    }

    // Livrer
    @PatchMapping("/{id}/livrer")
    public ResponseEntity<CommandeResponseDTO> livrer(
            @PathVariable Long id,
            HttpServletRequest request) {
        Long fellahId = (Long) request.getAttribute("userId");
        return ResponseEntity.ok(commandeService.livrer(id, fellahId));
    }

    // Détail commande
    @GetMapping("/{id}")
    public ResponseEntity<CommandeResponseDTO> getById(@PathVariable Long id) {
        return ResponseEntity.ok(commandeService.getById(id));
    }

    @PatchMapping("/{id}/lignes/{produitId}/quantite")
public ResponseEntity<CommandeResponseDTO> modifierQuantite(
        @PathVariable Long id,
        @PathVariable Long produitId,
        @RequestParam Integer quantite,
        HttpServletRequest request) {
    Long clientId = (Long) request.getAttribute("userId");
    return ResponseEntity.ok(
        commandeService.modifierQuantiteLigne(id, produitId, quantite, clientId)
    );
}



    
}