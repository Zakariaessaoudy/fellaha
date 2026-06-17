package com.fellah.backend.service;

import com.fellah.backend.dto.request.admin.AdminProductRequest;
import com.fellah.backend.dto.response.admin.AdminProductListResponse;
import com.fellah.backend.dto.response.admin.AdminProductListResponse.ProductCreated;
import com.fellah.backend.dto.response.admin.AdminProductListResponse.ProductItem;
import com.fellah.backend.dto.response.admin.AdminProductListResponse.ProductStatusUpdated;
import com.fellah.backend.dto.response.admin.AdminProductListResponse.ProductUpdated;
import com.fellah.backend.exception.ResourceNotFoundException;
import com.fellah.backend.model.Categorie;
import com.fellah.backend.model.PhotoProduit;
import com.fellah.backend.model.Produit;
import com.fellah.backend.model.Utilisateur;
import com.fellah.backend.model.enums.Role;
import com.fellah.backend.model.enums.StatutProduit;
import com.fellah.backend.model.enums.Unite;
import com.fellah.backend.repository.AvisProduitRepository;
import com.fellah.backend.repository.CategorieRepository;
import com.fellah.backend.repository.PhotoProduitRepository;
import com.fellah.backend.repository.ProduitRepository;
import com.fellah.backend.repository.UtilisateurRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.time.ZoneOffset;
import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class AdminProductService {

    private final ProduitRepository produitRepository;
    private final CategorieRepository categorieRepository;
    private final UtilisateurRepository utilisateurRepository;
    private final AvisProduitRepository avisProduitRepository;
    private final PhotoProduitRepository photoProduitRepository;
    private final CloudinaryService cloudinaryService;

    public AdminProductListResponse listProducts(int page, int size, String search, Long categoryId, String status) {
        int safePage = Math.max(page - 1, 0);
        int safeSize = Math.min(Math.max(size, 1), 100);
        String q = blankToNull(search);
        StatutProduit parsedStatus = parseStatus(status);

        List<Produit> filtered = produitRepository
                .findAll(Sort.by(Sort.Direction.DESC, "dateCreation"))
                .stream()
                .filter(product -> categoryId == null
                        || (product.getCategorie() != null && categoryId.equals(product.getCategorie().getId())))
                .filter(product -> parsedStatus == null || product.getStatut() == parsedStatus)
                .filter(product -> q == null || matchesProductSearch(product, q))
                .toList();

        List<ProductItem> items = filtered.stream()
                .skip((long) safePage * safeSize)
                .limit(safeSize)
                .map(this::toItem)
                .toList();

        int totalPages = filtered.isEmpty()
                ? 1
                : (int) Math.ceil((double) filtered.size() / safeSize);

        return new AdminProductListResponse(page, safeSize, filtered.size(), totalPages, items);
    }

    @Transactional
    public ProductCreated createProduct(AdminProductRequest request, List<MultipartFile> images) throws IOException {
        Produit produit = new Produit();
        applyRequest(produit, request, true);
        Produit saved = produitRepository.save(produit);
        uploadImages(saved, images);
        return new ProductCreated(saved.getId(), saved.getNom(), toApiStatus(saved.getStatut()),
                valueOrNow(saved.getDateCreation()));
    }

    @Transactional
    public ProductUpdated updateProduct(Long id, AdminProductRequest request) {
        Produit produit = findProduct(id);
        applyRequest(produit, request, false);
        Produit saved = produitRepository.save(produit);
        return new ProductUpdated(saved.getId(), saved.getNom(), saved.getPrix(), LocalDateTime.now(ZoneOffset.UTC));
    }

    @Transactional
    public ProductStatusUpdated updateStatus(Long id, String status) {
        Produit produit = findProduct(id);
        produit.setStatut(parseRequiredStatus(status));
        Produit saved = produitRepository.save(produit);
        return new ProductStatusUpdated(saved.getId(), toApiStatus(saved.getStatut()), LocalDateTime.now(ZoneOffset.UTC));
    }

    @Transactional
    public void softDelete(Long id) {
        Produit produit = findProduct(id);
        produit.setStatut(StatutProduit.SUSPENDU);
        produitRepository.save(produit);
    }

    private void applyRequest(Produit produit, AdminProductRequest request, boolean creating) {
        if (request == null) {
            throw new IllegalArgumentException("Product payload is required");
        }
        if (request.name() != null) produit.setNom(request.name());
        if (request.description() != null) produit.setDescription(request.description());
        if (request.price() != null) produit.setPrix(request.price());
        if (request.stock() != null) produit.setQuantiteDisponible(request.stock());
        if (request.unit() != null) produit.setUnite(parseUnit(request.unit()));
        if (request.status() != null) produit.setStatut(parseRequiredStatus(request.status()));

        if (request.categoryId() != null) {
            Categorie category = categorieRepository.findById(request.categoryId())
                    .orElseThrow(() -> new ResourceNotFoundException("Categorie introuvable : " + request.categoryId()));
            produit.setCategorie(category);
        }

        if (request.farmerId() != null) {
            Utilisateur farmer = utilisateurRepository.findById(request.farmerId())
                    .orElseThrow(() -> new ResourceNotFoundException("Fellah introuvable : " + request.farmerId()));
            if (farmer.getRole() != Role.FELLAH && farmer.getRole() != Role.ADMIN) {
                throw new IllegalArgumentException("farmerId must reference a FELLAH account");
            }
            produit.setFellah(farmer);
        } else if (creating && produit.getFellah() == null) {
            Utilisateur farmer = utilisateurRepository.findByRoleAndActifTrue(Role.FELLAH)
                    .stream()
                    .findFirst()
                    .orElseThrow(() -> new IllegalStateException("Aucun compte FELLAH actif disponible"));
            produit.setFellah(farmer);
        }

        if (creating) {
            require(produit.getNom(), "name");
            require(produit.getPrix(), "price");
            require(produit.getCategorie(), "categoryId");
            require(produit.getFellah(), "farmerId");
            if (produit.getUnite() == null) produit.setUnite(Unite.UNITE);
            if (produit.getQuantiteDisponible() == null) produit.setQuantiteDisponible(0);
            if (produit.getStatut() == null) produit.setStatut(StatutProduit.ACTIF);
        }
    }

    private void uploadImages(Produit product, List<MultipartFile> images) throws IOException {
        if (images == null || images.isEmpty()) return;
        int order = 0;
        for (MultipartFile image : images) {
            if (image == null || image.isEmpty()) continue;
            Map uploaded = cloudinaryService.upload(image, "fellah/produits");
            PhotoProduit photo = new PhotoProduit();
            photo.setProduit(product);
            photo.setOrdre(order++);
            photo.setUrl((String) uploaded.get("secure_url"));
            photo.setPublicId((String) uploaded.get("public_id"));
            photoProduitRepository.save(photo);
        }
    }

    private ProductItem toItem(Produit product) {
        Double rating = avisProduitRepository.averageNoteByProduitId(product.getId());
        return new ProductItem(
                product.getId(),
                product.getNom(),
                product.getCategorie() == null ? "Sans categorie" : product.getCategorie().getNom(),
                product.getFellah() == null ? "Sans fellah" : product.getFellah().getNom(),
                product.getPrix(),
                "MAD",
                product.getQuantiteDisponible(),
                toApiStatus(product.getStatut()),
                rating == null ? 0.0 : Math.round(rating * 10.0) / 10.0
        );
    }

    private Produit findProduct(Long id) {
        return produitRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Produit introuvable : " + id));
    }

    private StatutProduit parseStatus(String status) {
        return status == null || status.isBlank() ? null : parseRequiredStatus(status);
    }

    private StatutProduit parseRequiredStatus(String status) {
        if (status == null || status.isBlank()) {
            throw new IllegalArgumentException("status is required");
        }
        return switch (status.trim().toUpperCase()) {
            case "ACTIVE", "ACTIF" -> StatutProduit.ACTIF;
            case "INACTIVE", "PENDING", "SUSPENDED", "SUSPENDU" -> StatutProduit.SUSPENDU;
            case "OUT_OF_STOCK", "EPUISE" -> StatutProduit.EPUISE;
            default -> throw new IllegalArgumentException("Invalid product status: " + status);
        };
    }

    private String toApiStatus(StatutProduit status) {
        return switch (status) {
            case ACTIF -> "ACTIVE";
            case EPUISE, SUSPENDU -> "INACTIVE";
        };
    }

    private Unite parseUnit(String unit) {
        if (unit == null || unit.isBlank()) return Unite.UNITE;
        return switch (unit.trim().toUpperCase()) {
            case "KG", "KILO", "KILOGRAMME" -> Unite.KG;
            case "L", "LITRE" -> Unite.LITRE;
            case "BOTTE" -> Unite.BOTTE;
            case "CAISSE" -> Unite.CAISSE;
            default -> Unite.UNITE;
        };
    }

    private String blankToNull(String value) {
        return value == null || value.isBlank() ? null : value.trim();
    }

    private boolean matchesProductSearch(Produit product, String query) {
        String normalized = query.toLowerCase();
        return containsIgnoreCase(product.getNom(), normalized)
                || containsIgnoreCase(product.getDescription(), normalized)
                || (product.getFellah() != null
                && containsIgnoreCase(product.getFellah().getNom(), normalized));
    }

    private boolean containsIgnoreCase(String value, String normalizedQuery) {
        return value != null && value.toLowerCase().contains(normalizedQuery);
    }

    private LocalDateTime valueOrNow(LocalDateTime value) {
        return value == null ? LocalDateTime.now(ZoneOffset.UTC) : value;
    }

    private void require(Object value, String field) {
        if (value == null || (value instanceof String s && s.isBlank())) {
            throw new IllegalArgumentException(field + " is required");
        }
        if (value instanceof BigDecimal decimal && decimal.signum() < 0) {
            throw new IllegalArgumentException(field + " must be positive");
        }
    }
}
