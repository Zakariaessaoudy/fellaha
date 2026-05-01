package com.fellah.backend.service;
public interface ProduitService {
    ProduitResponseDTO creer(ProduitRequestDTO dto, Long fellahId);
    ProduitResponseDTO modifier(Long id, ProduitRequestDTO dto, Long fellahId);
    void supprimer(Long id, Long fellahId);
    ProduitResponseDTO getById(Long id);
    Page<ProduitResponseDTO> listerActifs(Pageable pageable);
    Page<ProduitResponseDTO> listerParFellah(Long fellahId, Pageable pageable);
    Page<ProduitResponseDTO> listerParCategorie(Long categorieId, Pageable pageable);
}