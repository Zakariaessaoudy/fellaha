package com.fellah.backend.service;

import com.fellah.backend.repository.LignePanierRepository;
import com.fellah.backend.repository.PanierRepository;
import com.fellah.backend.dto.request.LignePanierRequestDTO;
import com.fellah.backend.dto.response.LignePanierResponseDTO;
import com.fellah.backend.dto.response.PanierResponseDTO;
import com.fellah.backend.dto.response.ProduitResponseDTO;
import com.fellah.backend.exception.ResourceNotFoundException;
import com.fellah.backend.model.*;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;

@Slf4j
@Service
@RequiredArgsConstructor
@Transactional
public class PanierService {

    private final PanierRepository panierRepository;
    private final LignePanierRepository lignePanierRepository;
    private final UtilisateurService utilisateurService;
    private final ProduitService produitService;

    // ✅ Voir ou créer panier
    public PanierResponseDTO getOuCreerPanier(Long clientId) {
        Panier panier = getOuCreerEntity(clientId);
        return toDTO(panier);
    }

    // ✅ Ajouter produit avec quantité (défaut = 1)
    public PanierResponseDTO ajouterProduit(Long clientId, LignePanierRequestDTO dto) {
        Panier panier = getOuCreerEntity(clientId);

        // Récupérer le produit
        ProduitResponseDTO produitDTO = produitService.getById(dto.getProduitId());

        // Quantité par défaut = 1
        int quantite = (dto.getQuantite() != null && dto.getQuantite() > 0)
                ? dto.getQuantite() : 1;

        // Vérifier stock
        if (quantite > produitDTO.getQuantiteDisponible()) {
            throw new RuntimeException("Stock insuffisant");
        }

        Optional<LignePanier> ligneExistante = lignePanierRepository
                .findByPanierIdAndProduitId(panier.getId(), dto.getProduitId());

        if (ligneExistante.isPresent()) {
            // ✅ Produit déjà dans panier → additionner
            LignePanier ligne = ligneExistante.get();
            int nouvelleQuantite = ligne.getQuantite() + quantite;

            if (nouvelleQuantite > produitDTO.getQuantiteDisponible()) {
                throw new RuntimeException("Stock insuffisant");
            }

            ligne.setQuantite(nouvelleQuantite);
            ligne.setPrixUnitaire(produitDTO.getPrix());
            lignePanierRepository.save(ligne);
        } else {
            // ✅ Nouveau produit → ajouter
            Produit produit = produitService.findEntityById(dto.getProduitId());

            LignePanier ligne = new LignePanier();
            ligne.setPanier(panier);
            ligne.setProduit(produit);
            ligne.setQuantite(quantite);
            ligne.setPrixUnitaire(produitDTO.getPrix());
            lignePanierRepository.save(ligne);
        }

        log.info("Produit {} ajouté au panier client {}", dto.getProduitId(), clientId);
        return toDTO(panierRepository.findById(panier.getId()).orElseThrow());
    }

    // ✅ Modifier quantité
    public PanierResponseDTO modifierQuantite(Long clientId, Long produitId, Integer quantite) {
        Panier panier = getOuCreerEntity(clientId);

        LignePanier ligne = lignePanierRepository
                .findByPanierIdAndProduitId(panier.getId(), produitId)
                .orElseThrow(() -> new ResourceNotFoundException("Produit non trouvé dans le panier"));

        if (quantite <= 0) {
            // ✅ Quantité 0 → supprimer
            lignePanierRepository.delete(ligne);
        } else {
            // Vérifier stock
            ProduitResponseDTO produitDTO = produitService.getById(produitId);
            if (quantite > produitDTO.getQuantiteDisponible()) {
                throw new RuntimeException("Stock insuffisant");
            }
            ligne.setQuantite(quantite);
            lignePanierRepository.save(ligne);
        }

        return toDTO(panierRepository.findById(panier.getId()).orElseThrow());
    }

    // ✅ Supprimer produit
    public PanierResponseDTO supprimerProduit(Long clientId, Long produitId) {
        Panier panier = getOuCreerEntity(clientId);

        LignePanier ligne = lignePanierRepository
                .findByPanierIdAndProduitId(panier.getId(), produitId)
                .orElseThrow(() -> new ResourceNotFoundException("Produit non trouvé dans le panier"));

        lignePanierRepository.delete(ligne);
        log.info("Produit {} supprimé du panier client {}", produitId, clientId);
        return toDTO(panierRepository.findById(panier.getId()).orElseThrow());
    }

    // ✅ Vider panier
    public void viderPanier(Long clientId) {
        Panier panier = getOuCreerEntity(clientId);
        lignePanierRepository.deleteByPanierId(panier.getId());
        log.info("Panier vidé pour client {}", clientId);
    }

    // ✅ Entité panier
    public Panier getOuCreerEntity(Long clientId) {
        return panierRepository.findByClientId(clientId)
                .orElseGet(() -> {
                    Utilisateur client = utilisateurService.findById(clientId);
                    Panier nouveau = new Panier();
                    nouveau.setClient(client);
                    return panierRepository.save(nouveau);
                });
    }

    // ✅ toDTO
    private PanierResponseDTO toDTO(Panier panier) {
        List<LignePanier> lignes = lignePanierRepository.findByPanierId(panier.getId());

        List<LignePanierResponseDTO> lignesDTO = lignes.stream()
                .map(l -> {
                    String photo = l.getProduit().getPhotos().stream()
                            .filter(p -> p.getOrdre() == 0)
                            .map(PhotoProduit::getUrl)
                            .findFirst()
                            .orElse(null);

                    return LignePanierResponseDTO.builder()
                            .id(l.getId())
                            .produitId(l.getProduit().getId())
                            .nomProduit(l.getProduit().getNom())
                            .photoPrincipale(photo)
                            .prixUnitaire(l.getPrixUnitaire())
                            .quantite(l.getQuantite())
                            .sousTotal(l.getPrixUnitaire()
                                    .multiply(BigDecimal.valueOf(l.getQuantite())))
                            .build();
                })
                .toList();

        BigDecimal total = lignesDTO.stream()
                .map(LignePanierResponseDTO::getSousTotal)
                .reduce(BigDecimal.ZERO, BigDecimal::add);

        return PanierResponseDTO.builder()
                .id(panier.getId())
                .clientId(panier.getClient().getId())
                .nomClient(panier.getClient().getNom())
                .lignes(lignesDTO)
                .total(total)
                .nombreArticles(lignesDTO.size())
                .dateModification(panier.getDateModification())
                .build();
    }
}