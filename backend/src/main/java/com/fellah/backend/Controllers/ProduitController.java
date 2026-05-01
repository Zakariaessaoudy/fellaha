package com.fellah.backend.Controllers;

import ...;

@RestController
@RequestMapping("/api/v1/produits")
@RequiredArgsConstructor
public class ProduitController {

    private final ProduitService produitService;

    @PostMapping(consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<ProduitResponseDTO> creer(
            @RequestPart("produit") @Valid ProduitRequestDTO dto,
            @RequestPart(value = "photos", required = false) List<MultipartFile> photos) throws IOException {

        Long fellahId = 1L; // temporaire
        return ResponseEntity.status(201)
                .body(produitService.creer(dto, photos, fellahId));
    }

    @GetMapping("/{id}")
    public ResponseEntity<ProduitResponseDTO> getById(@PathVariable Long id) {
        return ResponseEntity.ok(produitService.getById(id));
    }

    @GetMapping
    public ResponseEntity<Page<ProduitResponseDTO>> lister(Pageable pageable) {
        return ResponseEntity.ok(produitService.listerActifs(pageable));
    }

    @PutMapping("/{id}")
    public ResponseEntity<ProduitResponseDTO> modifier(
            @PathVariable Long id,
            @Valid @RequestBody ProduitRequestDTO dto) {
        Long fellahId = 1L; // temporaire
        return ResponseEntity.ok(produitService.modifier(id, dto, fellahId));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> supprimer(@PathVariable Long id) {
        Long fellahId = 1L; // temporaire
        produitService.supprimer(id, fellahId);
        return ResponseEntity.noContent().build();
    }
}