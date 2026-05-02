package com.fellah.backend.controller;

import com.fellah.backend.dto.response.PhotoProduitResponseDTO;

import com.fellah.backend.service.PhotoProduitService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;

@RestController
@RequestMapping("/api/v1/produits/{produitId}/photos")
@RequiredArgsConstructor
public class PhotoProduitController {

    private final PhotoProduitService photoService;

    @PostMapping(consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<PhotoProduitResponseDTO> upload(
            @PathVariable Long produitId,
            @RequestParam("file") MultipartFile file,
            @RequestParam(value = "principale", defaultValue = "false") boolean principale)
            throws IOException {

        return ResponseEntity.status(201)
                .body(photoService.ajouterPhoto(produitId, file, principale));
    }

    @DeleteMapping("/{photoId}")
    public ResponseEntity<Void> supprimer(@PathVariable Long photoId) throws IOException {
        photoService.supprimerPhoto(photoId);
        return ResponseEntity.noContent().build();
    }
}