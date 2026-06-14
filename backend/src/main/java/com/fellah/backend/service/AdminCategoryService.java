package com.fellah.backend.service;

import com.fellah.backend.dto.request.admin.AdminCategoryRequest;
import com.fellah.backend.dto.response.admin.AdminCategoryListResponse;
import com.fellah.backend.dto.response.admin.AdminCategoryListResponse.CategoryCreated;
import com.fellah.backend.dto.response.admin.AdminCategoryListResponse.CategoryItem;
import com.fellah.backend.dto.response.admin.AdminCategoryListResponse.CategoryUpdated;
import com.fellah.backend.exception.ResourceNotFoundException;
import com.fellah.backend.model.Categorie;
import com.fellah.backend.repository.CategorieRepository;
import com.fellah.backend.repository.ProduitRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.text.Normalizer;
import java.time.LocalDateTime;
import java.time.ZoneOffset;
import java.util.List;
import java.util.Locale;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class AdminCategoryService {

    private final CategorieRepository categorieRepository;
    private final ProduitRepository produitRepository;

    public AdminCategoryListResponse listCategories() {
        List<CategoryItem> items = categorieRepository.findAll().stream()
                .map(this::toItem)
                .toList();
        return new AdminCategoryListResponse(items);
    }

    @Transactional
    public CategoryCreated createCategory(AdminCategoryRequest request) {
        if (request == null || request.name() == null || request.name().isBlank()) {
            throw new IllegalArgumentException("name is required");
        }
        if (categorieRepository.existsByNom(request.name())) {
            throw new IllegalStateException("Category name already exists");
        }
        Categorie category = new Categorie();
        category.setNom(request.name().trim());
        Categorie saved = categorieRepository.save(category);
        return new CategoryCreated(saved.getId(), saved.getNom(), slugFor(saved), 0L,
                LocalDateTime.now(ZoneOffset.UTC));
    }

    @Transactional
    public CategoryUpdated updateCategory(Long id, AdminCategoryRequest request) {
        Categorie category = findCategory(id);
        if (request.name() != null && !request.name().isBlank()) {
            category.setNom(request.name().trim());
        }
        Categorie saved = categorieRepository.save(category);
        return new CategoryUpdated(saved.getId(), saved.getNom(), LocalDateTime.now(ZoneOffset.UTC));
    }

    @Transactional
    public void deleteCategory(Long id) {
        Categorie category = findCategory(id);
        long productCount = produitRepository.countByCategorieId(id);
        if (productCount > 0) {
            throw new IllegalStateException("Category still has linked products");
        }
        categorieRepository.delete(category);
    }

    private CategoryItem toItem(Categorie category) {
        return new CategoryItem(
                category.getId(),
                category.getNom(),
                slugFor(category),
                produitRepository.countByCategorieId(category.getId())
        );
    }

    private Categorie findCategory(Long id) {
        return categorieRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Categorie introuvable : " + id));
    }

    private String slugFor(Categorie category) {
        String normalized = Normalizer.normalize(category.getNom(), Normalizer.Form.NFD)
                .replaceAll("\\p{M}", "")
                .toLowerCase(Locale.ROOT)
                .replaceAll("[^a-z0-9]+", "-")
                .replaceAll("(^-|-$)", "");
        return normalized.isBlank() ? String.valueOf(category.getId()) : normalized;
    }

}
