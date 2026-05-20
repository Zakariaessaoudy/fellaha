package com.fellah.backend.controller;

import com.fellah.backend.dto.request.AdminUpdateUserStatusRequest;
import com.fellah.backend.dto.response.admin.AdminUpdateStatusResponse;
import com.fellah.backend.dto.response.admin.AdminUserDetailResponse;
import com.fellah.backend.dto.response.admin.AdminUserListResponse;
import com.fellah.backend.exception.ResourceNotFoundException;
import com.fellah.backend.service.AdminUserService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

/**
 * Gestion des utilisateurs depuis le tableau de bord admin.
 *
 * ┌─────────────────────────────────────────────────────────────────────────┐
 * │ GET    /api/admin/users                   liste paginée + filtres       │
 * │ GET    /api/admin/users/{id}              profil complet                │
 * │ PATCH  /api/admin/users/{id}/status       activer / suspendre           │
 * │ DELETE /api/admin/users/{id}              suppression définitive        │
 * └─────────────────────────────────────────────────────────────────────────┘
 *
 * Sécurité : tous les endpoints sont sous /api/admin/** → hasRole("ADMIN")
 * configuré dans SecurityConfig.
 */
@Slf4j
@RestController
@RequestMapping("/api/admin/users")
@RequiredArgsConstructor
public class AdminUserController {

    private final AdminUserService adminUserService;

    // =========================================================================
    // 1. GET /api/admin/users
    // =========================================================================

    /**
     * Liste paginée des utilisateurs avec filtres optionnels.
     *
     * @param page   numéro de page (1-based, défaut 1)
     * @param size   taille de page (défaut 20, max 100)
     * @param search recherche libre sur nom / email / téléphone
     * @param status filtre statut : ACTIVE | SUSPENDED | (vide = tous)
     * @return 200 + {@link AdminUserListResponse}
     */
    @GetMapping
    public ResponseEntity<AdminUserListResponse> listUsers(
            @RequestParam(defaultValue = "1")  int    page,
            @RequestParam(defaultValue = "20") int    size,
            @RequestParam(defaultValue = "")   String search,
            @RequestParam(defaultValue = "")   String status) {

        log.info("GET /api/admin/users page={} size={} search='{}' status={}",
                page, size, search, status);

        if (size < 1 || size > 100) {
            return ResponseEntity.badRequest().build();
        }

        return ResponseEntity.ok(
                adminUserService.listUsers(page, size,
                        search.isBlank()  ? null : search,
                        status.isBlank()  ? null : status)
        );
    }

    // =========================================================================
    // 2. GET /api/admin/users/{id}
    // =========================================================================

    /**
     * Retourne le profil complet d'un utilisateur avec ses statistiques.
     *
     * @param id identifiant de l'utilisateur
     * @return 200 + {@link AdminUserDetailResponse} | 404 si introuvable
     */
    @GetMapping("/{id}")
    public ResponseEntity<?> getUserById(@PathVariable Long id) {
        log.info("GET /api/admin/users/{}", id);
        try {
            return ResponseEntity.ok(adminUserService.getUserById(id));
        } catch (ResourceNotFoundException e) {
            return ResponseEntity.status(404).body(Map.of("error", e.getMessage()));
        }
    }

    // =========================================================================
    // 3. PATCH /api/admin/users/{id}/status
    // =========================================================================

    /**
     * Active ou suspend le compte d'un utilisateur.
     *
     * @param id      identifiant de l'utilisateur cible
     * @param request corps {@code { "status": "SUSPENDED", "reason": "..." }}
     * @return 200 + {@link AdminUpdateStatusResponse}
     *         | 400 statut invalide
     *         | 404 utilisateur introuvable
     *         | 409 statut déjà appliqué ou opération interdite
     */
    @PatchMapping("/{id}/status")
    public ResponseEntity<?> updateUserStatus(
            @PathVariable Long id,
            @Valid @RequestBody AdminUpdateUserStatusRequest request) {

        log.info("PATCH /api/admin/users/{}/status → {} | motif : {}",
                id, request.status(), request.reason());

        try {
            AdminUpdateStatusResponse response =
                    adminUserService.updateStatus(id, request.status(), request.reason());
            return ResponseEntity.ok(response);

        } catch (ResourceNotFoundException e) {
            return ResponseEntity.status(404).body(Map.of("error", e.getMessage()));
        } catch (IllegalStateException e) {
            return ResponseEntity.status(409).body(Map.of("error", e.getMessage()));
        }
    }

    // =========================================================================
    // 4. DELETE /api/admin/users/{id}
    // =========================================================================

    /**
     * Supprime définitivement un utilisateur et toutes ses données associées.
     * ⚠️ Action irréversible.
     *
     * @param id identifiant de l'utilisateur à supprimer
     * @return 200 + message de confirmation
     *         | 404 utilisateur introuvable
     *         | 409 suppression interdite (ex. compte ADMIN)
     */
    @DeleteMapping("/{id}")
    public ResponseEntity<?> deleteUser(@PathVariable Long id) {
        log.warn("DELETE /api/admin/users/{} — suppression définitive", id);
        try {
            adminUserService.deleteUser(id);
            return ResponseEntity.ok(
                    Map.of("message", "User " + id + " deleted successfully."));

        } catch (ResourceNotFoundException e) {
            return ResponseEntity.status(404).body(Map.of("error", e.getMessage()));
        } catch (IllegalStateException e) {
            return ResponseEntity.status(409).body(Map.of("error", e.getMessage()));
        }
    }
}