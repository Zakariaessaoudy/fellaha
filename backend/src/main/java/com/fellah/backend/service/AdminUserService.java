package com.fellah.backend.service;

import com.fellah.backend.dto.response.admin.AdminUpdateStatusResponse;
import com.fellah.backend.dto.response.admin.AdminUserDetailResponse;
import com.fellah.backend.dto.response.admin.AdminUserListResponse;
import com.fellah.backend.dto.response.admin.AdminUserListResponse.UserItem;
import com.fellah.backend.exception.ResourceNotFoundException;
import com.fellah.backend.model.Utilisateur;
import com.fellah.backend.model.enums.Role;
import com.fellah.backend.repository.CommandeRepository;
import com.fellah.backend.repository.UtilisateurRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.time.ZoneOffset;
import java.util.Comparator;
import java.util.List;
import java.util.stream.Collectors;

@Slf4j
@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class AdminUserService {

    private final UtilisateurRepository utilisateurRepository;
    private final CommandeRepository    commandeRepository;

    // =========================================================================
    // 1. GET /api/admin/users?page=&size=&search=&status=
    // =========================================================================

    /**
     * Retourne la liste paginée des utilisateurs avec filtres optionnels.
     *
     * @param page   numéro de page 1-based (converti en 0-based pour Spring Data)
     * @param size   taille de page (1–100)
     * @param search texte libre sur nom, email ou téléphone
     * @param status "ACTIVE" | "SUSPENDED" | null (tous)
     */
    public AdminUserListResponse listUsers(int page, int size, String search, String status) {
        int safePage = Math.max(page - 1, 0);           // API 1-based → Spring 0-based
        int safeSize = Math.min(Math.max(size, 1), 100);

        Boolean actif  = parseStatus(status);
        String  q      = (search == null || search.isBlank()) ? null : search.trim();

        List<Utilisateur> filtered = utilisateurRepository
                .findAll(Sort.by(Sort.Direction.DESC, "dateCreation"))
                .stream()
                .filter(user -> actif == null || user.isActif() == actif)
                .filter(user -> q == null || matchesUserSearch(user, q))
                .sorted(Comparator.comparing(Utilisateur::getDateCreation,
                        Comparator.nullsLast(Comparator.naturalOrder())).reversed())
                .toList();

        List<UserItem> items = filtered.stream()
                .skip((long) safePage * safeSize)
                .limit(safeSize)
                .map(this::toUserItem)
                .collect(Collectors.toList());

        int totalPages = filtered.isEmpty()
                ? 1
                : (int) Math.ceil((double) filtered.size() / safeSize);

        return new AdminUserListResponse(
                page,
                safeSize,
                filtered.size(),
                totalPages,
                items
        );
    }

    // =========================================================================
    // 2. GET /api/admin/users/{id}
    // =========================================================================

    /**
     * Retourne le profil complet d'un utilisateur avec ses statistiques de commandes.
     *
     * @param id identifiant de l'utilisateur
     * @throws ResourceNotFoundException si l'utilisateur n'existe pas
     */
    public AdminUserDetailResponse getUserById(Long id) {
        Utilisateur u = utilisateurRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException(
                        "Utilisateur introuvable avec l'id : " + id));

        long   totalOrders = commandeRepository.countByClientId(id);
        BigDecimal spent   = commandeRepository.sumMontantTotalByClientId(id);
        double totalSpent  = spent != null ? spent.doubleValue() : 0.0;

        return new AdminUserDetailResponse(
                u.getId(),
                u.getNom(),
                u.getEmail(),
                u.getTelephone(),
                u.getRole().name(),
                mapStatut(u.isActif()),
                u.getLocalisation(),
                u.getPhotoUrl(),
                u.getDescription(),
                totalOrders,
                totalSpent,
                u.getDateCreation()
        );
    }

    // =========================================================================
    // 3. PATCH /api/admin/users/{id}/status
    // =========================================================================

    /**
     * Active ou suspend le compte d'un utilisateur.
     * L'admin ne peut pas modifier son propre statut ni celui d'un autre ADMIN.
     *
     * @param id     identifiant de l'utilisateur cible
     * @param status "ACTIVE" ou "SUSPENDED"
     * @param reason motif (recommandé pour SUSPENDED, conservé pour l'audit)
     * @throws ResourceNotFoundException si l'utilisateur n'existe pas
     * @throws IllegalStateException     si l'action est déjà l'état courant ou interdite
     */
    @Transactional
    public AdminUpdateStatusResponse updateStatus(Long id, String status, String reason) {
        Utilisateur u = utilisateurRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException(
                        "Utilisateur introuvable avec l'id : " + id));

        if (u.getRole() == Role.ADMIN) {
            throw new IllegalStateException(
                    "Impossible de modifier le statut d'un autre administrateur");
        }

        boolean targetActif = "ACTIVE".equalsIgnoreCase(status);

        if (u.isActif() == targetActif) {
            throw new IllegalStateException(
                    "L'utilisateur est déjà en statut " + status);
        }

        u.setActif(targetActif);
        utilisateurRepository.save(u);

        log.info("Statut utilisateur {} ({}) → {} | motif : {}",
                id, u.getEmail(), status, reason);

        return new AdminUpdateStatusResponse(id, status, LocalDateTime.now(ZoneOffset.UTC));
    }

    // =========================================================================
    // 4. DELETE /api/admin/users/{id}
    // =========================================================================

    /**
     * Supprime définitivement un utilisateur et toutes ses données associées.
     * La suppression en cascade est gérée par les relations JPA (orphanRemoval=true).
     *
     * ⚠️  Irréversible — à utiliser avec précaution.
     * L'admin ne peut pas supprimer un autre compte ADMIN.
     *
     * @param id identifiant de l'utilisateur à supprimer
     * @throws ResourceNotFoundException si l'utilisateur n'existe pas
     * @throws IllegalStateException     si la cible est un ADMIN
     */
    @Transactional
    public void deleteUser(Long id) {
        Utilisateur u = utilisateurRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException(
                        "Utilisateur introuvable avec l'id : " + id));

        if (u.getRole() == Role.ADMIN) {
            throw new IllegalStateException(
                    "Suppression d'un compte administrateur interdite");
        }

        utilisateurRepository.delete(u);
        log.warn("Utilisateur {} ({}) supprimé définitivement", id, u.getEmail());
    }

    // =========================================================================
    // MAPPERS PRIVÉS
    // =========================================================================

    private UserItem toUserItem(Utilisateur u) {
        return new UserItem(
                u.getId(),
                u.getNom(),
                u.getEmail(),
                u.getTelephone(),
                u.getRole().name(),
                mapStatut(u.isActif()),
                u.getDateCreation()
        );
    }

    private boolean matchesUserSearch(Utilisateur user, String query) {
        String normalized = query.toLowerCase();
        return containsIgnoreCase(user.getNom(), normalized)
                || containsIgnoreCase(user.getEmail(), normalized)
                || containsIgnoreCase(user.getTelephone(), normalized);
    }

    private boolean containsIgnoreCase(String value, String normalizedQuery) {
        return value != null && value.toLowerCase().contains(normalizedQuery);
    }

    /**
     * Mappe boolean actif → string status API admin.
     * true  → "ACTIVE"
     * false → "SUSPENDED"
     */
    private String mapStatut(boolean actif) {
        return actif ? "ACTIVE" : "SUSPENDED";
    }

    /**
     * Convertit le paramètre status (String) de la requête HTTP en Boolean pour le repository.
     * "ACTIVE"    → true
     * "SUSPENDED" → false
     * null / ""   → null (pas de filtre)
     */
    private Boolean parseStatus(String status) {
        if (status == null || status.isBlank()) return null;
        return switch (status.toUpperCase()) {
            case "ACTIVE"    -> true;
            case "SUSPENDED" -> false;
            default          -> null;
        };
    }
}
