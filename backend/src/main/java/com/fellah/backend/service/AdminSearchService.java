package com.fellah.backend.service;

import com.fellah.backend.dto.response.admin.AdminSearchResponse;
import com.fellah.backend.dto.response.admin.AdminSearchResponse.OrderHit;
import com.fellah.backend.dto.response.admin.AdminSearchResponse.ProductHit;
import com.fellah.backend.dto.response.admin.AdminSearchResponse.Results;
import com.fellah.backend.dto.response.admin.AdminSearchResponse.UserHit;
import com.fellah.backend.model.Commande;
import com.fellah.backend.model.Produit;
import com.fellah.backend.model.Utilisateur;
import com.fellah.backend.model.enums.StatutCommande;
import com.fellah.backend.model.enums.StatutProduit;
import com.fellah.backend.repository.CommandeRepository;
import com.fellah.backend.repository.ProduitRepository;
import com.fellah.backend.repository.UtilisateurRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class AdminSearchService {

    private final UtilisateurRepository utilisateurRepository;
    private final ProduitRepository produitRepository;
    private final CommandeRepository commandeRepository;

    public AdminSearchResponse search(String query) {
        String normalized = query == null ? "" : query.trim();
        if (normalized.isBlank()) {
            return new AdminSearchResponse("", new Results(List.of(), List.of(), List.of()), 0);
        }

        PageRequest limit = PageRequest.of(0, 5);
        List<UserHit> users = utilisateurRepository.searchAdmin(normalized, limit).getContent().stream()
                .map(this::toUserHit)
                .toList();
        List<ProductHit> products = produitRepository.searchAdmin(normalized, limit).getContent().stream()
                .map(this::toProductHit)
                .toList();
        List<OrderHit> orders = commandeRepository.searchAdmin(normalized, limit).getContent().stream()
                .map(this::toOrderHit)
                .toList();

        int totalHits = users.size() + products.size() + orders.size();
        return new AdminSearchResponse(normalized, new Results(users, products, orders), totalHits);
    }

    private UserHit toUserHit(Utilisateur user) {
        return new UserHit(user.getId(), user.getNom(), user.getEmail(), user.getRole().name());
    }

    private ProductHit toProductHit(Produit product) {
        return new ProductHit(product.getId(), product.getNom(), product.getCategorie().getNom(),
                toProductStatus(product.getStatut()));
    }

    private OrderHit toOrderHit(Commande order) {
        return new OrderHit(order.getNumero(), order.getClient().getNom(), order.getMontantTotal().doubleValue(),
                toOrderStatus(order.getStatut()));
    }

    private String toProductStatus(StatutProduit status) {
        return switch (status) {
            case ACTIF -> "ACTIVE";
            case EPUISE, SUSPENDU -> "INACTIVE";
        };
    }

    private String toOrderStatus(StatutCommande status) {
        return switch (status) {
            case EN_ATTENTE -> "PENDING";
            case ACCEPTEE, EXPEDIEE -> "CONFIRMED";
            case LIVREE -> "DELIVERED";
            case REFUSEE, ANNULEE -> "CANCELLED";
        };
    }
}
