package com.fellah.backend.Controllers;

import org.apache.tomcat.util.http.parser.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import com.fellah.backend.DTOs.PhotoProduitResponseDTO;
import com.fellah.backend.service.PhotoProduitService;

@RestController
@RequestMapping("/api/v1/produits/{produitId}/photos")
@RequiredArgsConstructor
public class PhotoProduitController {

    private final PhotoProduitService photoService;

    @PostMapping(consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<PhotoProduitResponseDTO> upload(
            @PathVariable Long produitId,
            @RequestParam("file") MultipartFile file,
            @RequestParam(value = "principale", defaultValue = "false") boolean principale) throws IOException {
        return ResponseEntity.status(201)
                .body(photoService.ajouterPhoto(produitId, file, principale));
    }

    @DeleteMapping("/{photoId}")
    public ResponseEntity<Void> supprimer(@PathVariable Long photoId) throws IOException {
        photoService.supprimerPhoto(photoId);
        return ResponseEntity.noContent().build();
    }
}