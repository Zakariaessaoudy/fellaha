package com.fellah.backend.service;

import com.fellah.backend.dto.request.*;
import com.fellah.backend.dto.response.*;
import com.fellah.backend.repository.PhotoProduitRepository;
import com.fellah.backend.repository.ProduitRepository;
import com.fellah.backend.exception.ResourceNotFoundException;
import com.fellah.backend.model.*;
import com.fellah.backend.model.enums.StatutProduit;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.List;
import java.util.Map;

@Slf4j
@Service
@RequiredArgsConstructor
@Transactional
public class ProduitService {

    private final ProduitRepository produitRepository;
    private final PhotoProduitRepository photoProduitRepository;
    private final UtilisateurService utilisateurService;
    private final CategorieService categorieService;
    private final CloudinaryService cloudinaryService;

    public ProduitResponseDTO creer(ProduitRequestDTO dto, List<MultipartFile> photos, Long fellahId) throws IOException {
        Utilisateur fellah = utilisateurService.findById(fellahId);
        Categorie categorie = categorieService.findEntityById(dto.getCategorieId());

        Produit produit = new Produit();
        produit.setNom(dto.getNom());
        produit.setDescription(dto.getDescription());
        produit.setPrix(dto.getPrix());
        produit.setUnite(dto.getUnite());
        produit.setQuantiteDisponible(dto.getQuantiteDisponible());
        produit.setStatut(StatutProduit.ACTIF);
        produit.setFellah(fellah);
        produit.setCategorie(categorie);

        Produit saved = produitRepository.save(produit);

    if (photos != null && !photos.isEmpty()) {
    for (int i = 0; i < photos.size(); i++) {
        MultipartFile file = photos.get(i);
        if (!file.isEmpty()) {
            Map result = cloudinaryService.upload(file, "fellah/produits");
            PhotoProduit photo = new PhotoProduit();
            photo.setUrl((String) result.get("secure_url"));
            photo.setPublicId((String) result.get("public_id"));  // ✅ ajouter
            photo.setOrdre(i);
            photo.setProduit(saved);
            photoProduitRepository.save(photo);
        }
    }
}

        log.info("Produit créé : {} par fellah {}", saved.getNom(), fellahId);
        return toDTO(produitRepository.findById(saved.getId()).orElseThrow());
    }

    @Transactional(readOnly = true)
    public ProduitResponseDTO getById(Long id) {
        Produit produit = produitRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Produit introuvable : " + id));
        return toDTO(produit);
    }

    @Transactional(readOnly = true)
    public Page<ProduitResponseDTO> listerActifs(Pageable pageable) {
        return produitRepository.findByStatut(StatutProduit.ACTIF, pageable)
                .map(this::toDTO);
    }

    public ProduitResponseDTO modifier(Long id, ProduitRequestDTO dto, Long fellahId) {
        Produit produit = produitRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Produit introuvable : " + id));

        if (!produit.getFellah().getId().equals(fellahId)) {
            throw new RuntimeException("Non autorisé à modifier ce produit");
        }

        Categorie categorie = categorieService.findEntityById(dto.getCategorieId());

        produit.setNom(dto.getNom());
        produit.setDescription(dto.getDescription());
        produit.setPrix(dto.getPrix());
        produit.setUnite(dto.getUnite());
        produit.setQuantiteDisponible(dto.getQuantiteDisponible());
        produit.setCategorie(categorie);

        if (dto.getQuantiteDisponible() == 0) {
            produit.setStatut(StatutProduit.EPUISE);
        } else if (produit.getStatut() == StatutProduit.EPUISE) {
            produit.setStatut(StatutProduit.ACTIF);
        }

        log.info("Produit modifié : {}", id);
        return toDTO(produitRepository.save(produit));
    }

    public void supprimer(Long id, Long fellahId) {
        Produit produit = produitRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Produit introuvable : " + id));

        if (!produit.getFellah().getId().equals(fellahId)) {
            throw new RuntimeException("Non autorisé à supprimer ce produit");
        }

        produitRepository.delete(produit);
        log.info("Produit supprimé : {}", id);
    }

private ProduitResponseDTO toDTO(Produit p) {
    List<PhotoProduit> photos = photoProduitRepository.findByProduitId(p.getId());

    List<PhotoProduitResponseDTO> photosDTO = photos.stream()
            .map(ph -> PhotoProduitResponseDTO.builder()
                    .id(ph.getId())
                    .url(ph.getUrl())
                    .publicId(ph.getPublicId())           
                    .ordre(ph.getOrdre())
                    .principale(ph.getOrdre() == 0)
                    .build())
            .toList();

    return ProduitResponseDTO.builder()
            .id(p.getId())
            .nom(p.getNom())
            .description(p.getDescription())
            .prix(p.getPrix())
            .unite(p.getUnite())
            .quantiteDisponible(p.getQuantiteDisponible())
            .statut(p.getStatut())
            .dateCreation(p.getDateCreation())
            .fellahId(p.getFellah().getId())
            .nomFellah(p.getFellah().getNom())
            .categorieId(p.getCategorie().getId())
            .nomCategorie(p.getCategorie().getNom())
            .photos(photosDTO)
            .build();
}

// ─────────── Par catégorie ───────────
@Transactional(readOnly = true)
public Page<ProduitResponseDTO> listerParCategorie(Long categorieId, Pageable pageable) {
    return produitRepository.findByCategorieIdAndStatut(categorieId, StatutProduit.ACTIF, pageable)
            .map(this::toDTO);
}

// ─────────── Par fellah ───────────
@Transactional(readOnly = true)
public Page<ProduitResponseDTO> listerParFellah(Long fellahId, Pageable pageable) {
    return produitRepository.findByFellahIdAndStatut(fellahId, StatutProduit.ACTIF, pageable)
            .map(this::toDTO);
}


public Produit findEntityById(Long id) {
    return produitRepository.findById(id)
            .orElseThrow(() -> new ResourceNotFoundException("Produit introuvable : " + id));
}

// ─────────── Par statut ───────────
@Transactional(readOnly = true)
public Page<ProduitResponseDTO> listerParStatut(String statut, Pageable pageable) {
    StatutProduit statutEnum = StatutProduit.valueOf(statut.toUpperCase());
    return produitRepository.findByStatut(statutEnum, pageable)
            .map(this::toDTO);
}

// ─────────── Recherche multi-critères ───────────
@Transactional(readOnly = true)
public Page<ProduitResponseDTO> rechercher(
        String nom,
        Long categorieId,
        Double prixMin,
        Double prixMax,
        String localisation,
        Pageable pageable) {
    return produitRepository.rechercher(nom, categorieId, prixMin, prixMax, localisation, pageable)
            .map(this::toDTO);
}

// ─────────── Changer statut ───────────
public ProduitResponseDTO changerStatut(Long id, String statut, Long fellahId) {
    Produit produit = produitRepository.findById(id)
            .orElseThrow(() -> new ResourceNotFoundException("Produit introuvable : " + id));

    if (!produit.getFellah().getId().equals(fellahId)) {
        throw new RuntimeException("Non autorisé");
    }

    produit.setStatut(StatutProduit.valueOf(statut.toUpperCase()));
    return toDTO(produitRepository.save(produit));
}
}