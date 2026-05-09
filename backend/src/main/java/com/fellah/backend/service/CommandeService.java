package com.fellah.backend.service;

import com.fellah.backend.Repository.CommandeRepository;
import com.fellah.backend.Repository.LignePanierRepository;
import com.fellah.backend.Repository.PhotoProduitRepository;
import com.fellah.backend.dto.request.CommandeRequestDTO;
import com.fellah.backend.dto.request.LigneCommandeRequestDTO;
import com.fellah.backend.dto.response.CommandeResponseDTO;
import com.fellah.backend.dto.response.LigneCommandeResponseDTO;
import com.fellah.backend.exception.ResourceNotFoundException;
import com.fellah.backend.model.*;
import com.fellah.backend.model.enums.StatutCommande;
import com.fellah.backend.model.enums.StatutProduit;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;
import java.util.Random;

@Slf4j
@Service
@RequiredArgsConstructor
@Transactional
public class CommandeService {

    private final CommandeRepository commandeRepository;
    private final ProduitService produitService;
    private final UtilisateurService utilisateurService;
    private final PanierService panierService;
    private final PhotoProduitRepository photoProduitRepository;
 private final LignePanierRepository lignePanierRepository; 

public CommandeResponseDTO creerDepuisPanier(Long clientId, CommandeRequestDTO dto) {
    Utilisateur client = utilisateurService.findById(clientId);
    Panier panier = panierService.getOuCreerEntity(clientId);

    List<LignePanier> lignes = lignePanierRepository.findByPanierId(panier.getId());

    if (lignes.isEmpty()) {
        throw new RuntimeException("Le panier est vide");
    }

    BigDecimal total = BigDecimal.ZERO;
    List<LigneCommande> lignesCommande = new ArrayList<>();
    Utilisateur fellah = null;

    for (LignePanier lignePanier : lignes) {   
        Produit produit = lignePanier.getProduit();

        if (produit.getStatut() != StatutProduit.ACTIF) {
            throw new RuntimeException("Produit " + produit.getNom() + " non disponible");
        }

        if (lignePanier.getQuantite() > produit.getQuantiteDisponible()) {
            throw new RuntimeException("Stock insuffisant pour " + produit.getNom());
        }

        if (fellah == null) fellah = produit.getFellah();

        BigDecimal sousTotal = produit.getPrix()
                .multiply(BigDecimal.valueOf(lignePanier.getQuantite()));
        total = total.add(sousTotal);

        LigneCommande ligneCommande = new LigneCommande();
        ligneCommande.setProduit(produit);
        ligneCommande.setQuantite(lignePanier.getQuantite());
        ligneCommande.setPrixUnitaire(produit.getPrix());
        ligneCommande.setSousTotal(sousTotal);
        lignesCommande.add(ligneCommande);

        produit.setQuantiteDisponible(
            produit.getQuantiteDisponible() - lignePanier.getQuantite()
        );
        if (produit.getQuantiteDisponible() == 0) {
            produit.setStatut(StatutProduit.EPUISE);
        }
    }

    Commande commande = new Commande();
    commande.setNumero(genererNumero());
    commande.setStatut(StatutCommande.EN_ATTENTE);
    commande.setMontantTotal(total);
    commande.setAdresseLivraison(dto.getAdresseLivraison());
    commande.setVilleLivraison(dto.getVilleLivraison());
    commande.setClient(client);
    commande.setFellah(fellah);

    Commande saved = commandeRepository.save(commande);

    for (LigneCommande ligne : lignesCommande) {
        ligne.setCommande(saved);
    }
    saved.setLignes(lignesCommande);
    commandeRepository.save(saved);

    // ✅ Vider panier
    panierService.viderPanier(clientId);

    log.info("Commande créée : {} pour client {}", saved.getNumero(), clientId);
    return toDTO(saved);
}

   
    /**
     * Récupérer une commande par ID
     */
    @Transactional(readOnly = true)
    public CommandeResponseDTO getById(Long id) {
        Commande commande = commandeRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Commande introuvable : " + id));
        return toDTO(commande);
    }

    /**
     * Mes commandes (client)
     */
    @Transactional(readOnly = true)
    public Page<CommandeResponseDTO> mesCommandesClient(Long clientId, Pageable pageable) {
        return commandeRepository.findByClientId(clientId, pageable).map(this::toDTO);
    }

    /**
     * Commandes reçues (fellah)
     */
    @Transactional(readOnly = true)
    public Page<CommandeResponseDTO> commandesRecues(Long fellahId, Pageable pageable) {
        return commandeRepository.findByFellahId(fellahId, pageable).map(this::toDTO);
    }

    /**
     * Accepter une commande (fellah)
     */
    public CommandeResponseDTO accepter(Long commandeId, Long fellahId) {
        Commande commande = getCommande(commandeId);
        verifierFellah(commande, fellahId);

        if (commande.getStatut() != StatutCommande.EN_ATTENTE) {
            throw new RuntimeException("Commande ne peut pas être acceptée");
        }

        commande.setStatut(StatutCommande.ACCEPTEE);
        commande.setDateAcceptation(LocalDateTime.now());
        log.info("Commande {} acceptée", commande.getNumero());
        return toDTO(commandeRepository.save(commande));
    }

    /**
     * Refuser une commande (fellah)
     */
    public CommandeResponseDTO refuser(Long commandeId, Long fellahId, String motif) {
        Commande commande = getCommande(commandeId);
        verifierFellah(commande, fellahId);

        if (commande.getStatut() != StatutCommande.EN_ATTENTE) {
            throw new RuntimeException("Commande ne peut pas être refusée");
        }

        // Remettre le stock
        for (LigneCommande ligne : commande.getLignes()) {
            Produit produit = ligne.getProduit();
            produit.setQuantiteDisponible(produit.getQuantiteDisponible() + ligne.getQuantite());
            if (produit.getStatut() == StatutProduit.EPUISE) {
                produit.setStatut(StatutProduit.ACTIF);
            }
        }

        commande.setStatut(StatutCommande.REFUSEE);
        commande.setMotifRefus(motif);
        log.info("Commande {} refusée", commande.getNumero());
        return toDTO(commandeRepository.save(commande));
    }

    /**
     * Expédier une commande (fellah)
     */
    public CommandeResponseDTO expedier(Long commandeId, Long fellahId) {
        Commande commande = getCommande(commandeId);
        verifierFellah(commande, fellahId);

        if (commande.getStatut() != StatutCommande.ACCEPTEE) {
            throw new RuntimeException("Commande doit être acceptée avant expédition");
        }

        commande.setStatut(StatutCommande.EXPEDIEE);
        log.info("Commande {} expédiée", commande.getNumero());
        return toDTO(commandeRepository.save(commande));
    }

    /**
     * Livrer une commande (fellah)
     */
    public CommandeResponseDTO livrer(Long commandeId, Long fellahId) {
        Commande commande = getCommande(commandeId);
        verifierFellah(commande, fellahId);

        if (commande.getStatut() != StatutCommande.EXPEDIEE) {
            throw new RuntimeException("Commande doit être expédiée avant livraison");
        }

        commande.setStatut(StatutCommande.LIVREE);
        commande.setDateLivraison(LocalDateTime.now());
        log.info("Commande {} livrée", commande.getNumero());
        return toDTO(commandeRepository.save(commande));
    }

    /**
     * Annuler une commande (client)
     */
    public CommandeResponseDTO annuler(Long commandeId, Long clientId) {
        Commande commande = getCommande(commandeId);

        if (!commande.getClient().getId().equals(clientId)) {
            throw new RuntimeException("Non autorisé");
        }

        if (commande.getStatut() != StatutCommande.EN_ATTENTE) {
            throw new RuntimeException("Commande ne peut plus être annulée");
        }

        // Remettre le stock
        for (LigneCommande ligne : commande.getLignes()) {
            Produit produit = ligne.getProduit();
            produit.setQuantiteDisponible(produit.getQuantiteDisponible() + ligne.getQuantite());
            if (produit.getStatut() == StatutProduit.EPUISE) {
                produit.setStatut(StatutProduit.ACTIF);
            }
        }

        commande.setStatut(StatutCommande.ANNULEE);
        log.info("Commande {} annulée", commande.getNumero());
        return toDTO(commandeRepository.save(commande));
    }

    // ─────────── Helpers ───────────

    private Commande getCommande(Long id) {
        return commandeRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Commande introuvable : " + id));
    }

    private void verifierFellah(Commande commande, Long fellahId) {
        if (!commande.getFellah().getId().equals(fellahId)) {
            throw new RuntimeException("Non autorisé");
        }
    }

    private String genererNumero() {
        String date = LocalDateTime.now().format(DateTimeFormatter.ofPattern("yyyyMMdd"));
        String random = String.format("%04d", new Random().nextInt(9999));
        return "CMD-" + date + "-" + random;
    }

    private CommandeResponseDTO toDTO(Commande c) {
        List<LigneCommandeResponseDTO> lignesDTO = c.getLignes().stream()
                .map(l -> {
                    List<PhotoProduit> photos = photoProduitRepository.findByProduitId(l.getProduit().getId());
                    String photo = photos.stream()
                            .filter(p -> p.getOrdre() == 0)
                            .map(PhotoProduit::getUrl)
                            .findFirst()
                            .orElse(null);

                    return LigneCommandeResponseDTO.builder()
                            .id(l.getId())
                            .produitId(l.getProduit().getId())
                            .nomProduit(l.getProduit().getNom())
                            .photoPrincipale(photo)
                            .prixUnitaire(l.getPrixUnitaire())
                            .quantite(l.getQuantite())
                            .sousTotal(l.getSousTotal())
                            .build();
                })
                .toList();

        return CommandeResponseDTO.builder()
                .id(c.getId())
                .numero(c.getNumero())
                .statut(c.getStatut())
                .montantTotal(c.getMontantTotal())
                .adresseLivraison(c.getAdresseLivraison())
                .villeLivraison(c.getVilleLivraison())
                .dateCreation(c.getDateCreation())
                .dateAcceptation(c.getDateAcceptation())
                .dateLivraison(c.getDateLivraison())
                .motifRefus(c.getMotifRefus())
                .clientId(c.getClient().getId())
                .nomClient(c.getClient().getNom())
                .telephoneClient(c.getClient().getTelephone())
                .fellahId(c.getFellah().getId())
                .nomFellah(c.getFellah().getNom())
                .telephoneFellah(c.getFellah().getTelephone())
                .lignes(lignesDTO)
                .build();
    }


    public CommandeResponseDTO modifierQuantiteLigne(Long commandeId, Long produitId, Integer nouvelleQuantite, Long clientId) {
    Commande commande = getCommande(commandeId);

    // Vérifier que c'est le client
    if (!commande.getClient().getId().equals(clientId)) {
        throw new RuntimeException("Non autorisé");
    }

    // Seulement si EN_ATTENTE
    if (commande.getStatut() != StatutCommande.EN_ATTENTE) {
        throw new RuntimeException("Impossible de modifier une commande " + commande.getStatut());
    }

    // Trouver la ligne
    LigneCommande ligne = commande.getLignes().stream()
            .filter(l -> l.getProduit().getId().equals(produitId))
            .findFirst()
            .orElseThrow(() -> new ResourceNotFoundException("Produit non trouvé dans la commande"));

    Produit produit = ligne.getProduit();
    int diff = nouvelleQuantite - ligne.getQuantite();

    // Vérifier stock
    if (diff > 0 && diff > produit.getQuantiteDisponible()) {
        throw new RuntimeException("Stock insuffisant");
    }

    // Remettre/décrémenter stock
    produit.setQuantiteDisponible(produit.getQuantiteDisponible() - diff);

    // Mettre à jour ligne
    ligne.setQuantite(nouvelleQuantite);
    ligne.setSousTotal(ligne.getPrixUnitaire().multiply(BigDecimal.valueOf(nouvelleQuantite)));

    // Recalculer total commande
    BigDecimal nouveauTotal = commande.getLignes().stream()
            .map(LigneCommande::getSousTotal)
            .reduce(BigDecimal.ZERO, BigDecimal::add);
    commande.setMontantTotal(nouveauTotal);

    return toDTO(commandeRepository.save(commande));
}
}