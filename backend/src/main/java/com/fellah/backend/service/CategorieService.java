package com.fellah.backend.service;

import com.fellah.backend.dto.request.CategorieRequestDTO;    // ✅
import com.fellah.backend.dto.response.CategorieResponseDTO; 
import com.fellah.backend.Repository.CategorieRepository;
import com.fellah.backend.exception.ResourceNotFoundException;
import com.fellah.backend.model.Categorie;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Slf4j
@Service
@RequiredArgsConstructor
@Transactional
public class CategorieService {

    private final CategorieRepository categorieRepo;

    public CategorieResponseDTO creer(CategorieRequestDTO dto) {
        if (categorieRepo.existsByNom(dto.getNom()))
            throw new RuntimeException("Catégorie déjà existante");

        Categorie cat = new Categorie();
        cat.setNom(dto.getNom());
        cat.setIcone(dto.getIcone());
        return toDTO(categorieRepo.save(cat));
    }

    @Transactional(readOnly = true)
    public List<CategorieResponseDTO> listerToutes() {
        return categorieRepo.findAll().stream().map(this::toDTO).toList();
    }

    @Transactional(readOnly = true)
    public CategorieResponseDTO getById(Long id) {
        return toDTO(findEntityById(id));
    }

    public CategorieResponseDTO modifier(Long id, CategorieRequestDTO dto) {
        Categorie cat = findEntityById(id);
        cat.setNom(dto.getNom());
        cat.setIcone(dto.getIcone());
        return toDTO(categorieRepo.save(cat));
    }

    public void supprimer(Long id) {
        categorieRepo.deleteById(id);
    }

    // utilisé par ProduitService
    public Categorie findEntityById(Long id) {
        return categorieRepo.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Catégorie introuvable : " + id));
    }

    private CategorieResponseDTO toDTO(Categorie cat) {
        return CategorieResponseDTO.builder()
                .id(cat.getId())
                .nom(cat.getNom())
                .icone(cat.getIcone())
                .build();
    }
}