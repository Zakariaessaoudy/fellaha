package com.fellah.backend.controller;

import com.fellah.backend.dto.response.dashboard.ChartResponse;
import com.fellah.backend.dto.response.dashboard.NotificationsResponse;
import com.fellah.backend.dto.response.dashboard.OverviewResponse;
import com.fellah.backend.dto.response.dashboard.RecentOrdersResponse;
import com.fellah.backend.service.DashboardService;
import com.fellah.backend.service.NotificationAdminService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

/**
 * Endpoints du tableau de bord admin.
 *
 * ┌────────────────────────────────────────────────────────────────────────┐
 * │ GET /api/admin/dashboard/overview                                      │
 * │ GET /api/admin/dashboard/orders-by-day?range=7d|30d                   │
 * │ GET /api/admin/dashboard/registrations-by-week?range=30d              │
 * │ GET /api/admin/dashboard/recent-orders?limit=10                       │
 * │ GET /api/admin/dashboard/notifications                                 │
 * │ PATCH /api/admin/dashboard/notifications/read-all                     │
 * │ PATCH /api/admin/dashboard/notifications/{id}/read                    │
 * └────────────────────────────────────────────────────────────────────────┘
 *
 * Tous les endpoints sont protégés — rôle ADMIN requis via SecurityConfig.
 */
@Slf4j
@RestController
@RequestMapping("/api/admin/dashboard")
@RequiredArgsConstructor
public class DashboardController {

    private final DashboardService         dashboardService;
    private final NotificationAdminService notificationAdminService;

    // =========================================================================
    // Vue d'ensemble — KPI
    // =========================================================================

    @GetMapping("/overview")
    public ResponseEntity<OverviewResponse> getOverview() {
        log.info("GET /api/admin/dashboard/overview");
        return ResponseEntity.ok(dashboardService.getOverview());
    }

    @GetMapping("/orders-by-day")
    public ResponseEntity<ChartResponse> getOrdersByDay(
            @RequestParam(defaultValue = "7d") String range) {
        log.info("GET /api/admin/dashboard/orders-by-day?range={}", range);
        if (!range.matches("^(7d|30d)$")) return ResponseEntity.badRequest().build();
        return ResponseEntity.ok(dashboardService.getOrdersByDay(range));
    }

    @GetMapping("/registrations-by-week")
    public ResponseEntity<ChartResponse> getRegistrationsByWeek(
            @RequestParam(defaultValue = "30d") String range) {
        log.info("GET /api/admin/dashboard/registrations-by-week?range={}", range);
        if (!range.matches("^(30d)$")) return ResponseEntity.badRequest().build();
        return ResponseEntity.ok(dashboardService.getRegistrationsByWeek(range));
    }

    // =========================================================================
    // 4. GET /api/admin/dashboard/recent-orders?limit=10
    // =========================================================================

    /**
     * Retourne les N dernières commandes pour le tableau "Dernières commandes"
     * de la page d'accueil du dashboard.
     *
     * @param limit nombre de commandes à retourner (défaut 10, max 50)
     * @return 200 + {@link RecentOrdersResponse}
     */
    @GetMapping("/recent-orders")
    public ResponseEntity<RecentOrdersResponse> getRecentOrders(
            @RequestParam(defaultValue = "10") int limit) {

        log.info("GET /api/admin/dashboard/recent-orders?limit={}", limit);

        if (limit < 1 || limit > 50) {
            return ResponseEntity.badRequest().build();
        }

        return ResponseEntity.ok(dashboardService.getRecentOrders(limit));
    }

    // =========================================================================
    // 5. GET /api/admin/dashboard/notifications
    // =========================================================================

    /**
     * Retourne les 20 dernières notifications admin et le badge de non-lues.
     * Alimente le dropdown de la cloche dans le header du dashboard.
     *
     * @return 200 + {@link NotificationsResponse}
     */
    @GetMapping("/notifications")
    public ResponseEntity<NotificationsResponse> getNotifications() {
        log.info("GET /api/admin/dashboard/notifications");
        return ResponseEntity.ok(dashboardService.getNotifications());
    }

    // =========================================================================
    // 6. PATCH /api/admin/dashboard/notifications/read-all   (bonus UX)
    // =========================================================================

    /**
     * Marque toutes les notifications non lues comme lues.
     * Appelé quand l'admin ouvre le dropdown de la cloche.
     *
     * @return 200 + nombre de notifications mises à jour
     */
    @PatchMapping("/notifications/read-all")
    public ResponseEntity<Void> markAllNotificationsAsRead() {
        log.info("PATCH /api/admin/dashboard/notifications/read-all");
        notificationAdminService.markAllAsRead();
        return ResponseEntity.ok().build();
    }

    // =========================================================================
    // 7. PATCH /api/admin/dashboard/notifications/{id}/read  (bonus UX)
    // =========================================================================

    /**
     * Marque une notification individuelle comme lue.
     *
     * @param id identifiant de la notification
     * @return 204 No Content
     */
    @PatchMapping("/notifications/{id}/read")
    public ResponseEntity<Void> markNotificationAsRead(@PathVariable Long id) {
        log.info("PATCH /api/admin/dashboard/notifications/{}/read", id);
        notificationAdminService.markAsRead(id);
        return ResponseEntity.noContent().build();
    }
}


















// package com.fellah.backend.controller;

// import com.fellah.backend.dto.response.dashboard.ChartResponse;
// import com.fellah.backend.dto.response.dashboard.OverviewResponse;
// import com.fellah.backend.service.DashboardService;
// import lombok.RequiredArgsConstructor;
// import lombok.extern.slf4j.Slf4j;
// import org.springframework.http.ResponseEntity;
// import org.springframework.web.bind.annotation.*;

// /**
//  * Endpoints du tableau de bord admin — section "Vue d'ensemble".
//  *
//  * Tous les endpoints sont protégés par le filtre JWT (rôle ADMIN requis
//  * via SecurityConfig : /api/admin/** → hasRole("ADMIN")).
//  *
//  * ┌──────────────────────────────────────────────────────────────────┐
//  * │ GET /api/admin/dashboard/overview                                │
//  * │ GET /api/admin/dashboard/orders-by-day?range=7d|30d             │
//  * │ GET /api/admin/dashboard/registrations-by-week?range=30d        │
//  * └──────────────────────────────────────────────────────────────────┘
//  */
// @Slf4j
// @RestController
// @RequestMapping("/api/admin/dashboard")
// @RequiredArgsConstructor
// public class DashboardController {

//     private final DashboardService dashboardService;

//     // =========================================================================
//     // 1. GET /api/admin/dashboard/overview
//     // =========================================================================

//     /**
//      * Retourne les 4 cartes KPI du tableau de bord :
//      * utilisateurs inscrits (+ croissance), commandes du jour,
//      * produits actifs et note moyenne.
//      *
//      * @return 200 + {@link OverviewResponse}
//      */
//     @GetMapping("/overview")
//     public ResponseEntity<OverviewResponse> getOverview() {
//         log.info("GET /api/admin/dashboard/overview");
//         return ResponseEntity.ok(dashboardService.getOverview());
//     }

//     // =========================================================================
//     // 2. GET /api/admin/dashboard/orders-by-day
//     // =========================================================================

//     /**
//      * Retourne le nombre de commandes par jour pour le graphique en barres.
//      *
//      * @param range "7d" (défaut) ou "30d"
//      * @return 200 + {@link ChartResponse} avec étiquettes de jour en français
//      *         (ex. : LUN, MAR, MER… pour 7j / DD/MM pour 30j)
//      */
//     @GetMapping("/orders-by-day")
//     public ResponseEntity<ChartResponse> getOrdersByDay(
//             @RequestParam(defaultValue = "7d") String range) {

//         log.info("GET /api/admin/dashboard/orders-by-day?range={}", range);

//         if (!range.matches("^(7d|30d)$")) {
//             return ResponseEntity.badRequest().build();
//         }

//         return ResponseEntity.ok(dashboardService.getOrdersByDay(range));
//     }

//     // =========================================================================
//     // 3. GET /api/admin/dashboard/registrations-by-week
//     // =========================================================================

//     /**
//      * Retourne le nombre d'inscriptions par semaine ISO pour le graphique.
//      *
//      * @param range "30d" (défaut — seule valeur courante)
//      * @return 200 + {@link ChartResponse} avec étiquettes S1, S2, … S5
//      */
//     @GetMapping("/registrations-by-week")
//     public ResponseEntity<ChartResponse> getRegistrationsByWeek(
//             @RequestParam(defaultValue = "30d") String range) {

//         log.info("GET /api/admin/dashboard/registrations-by-week?range={}", range);

//         if (!range.matches("^(30d)$")) {
//             return ResponseEntity.badRequest().build();
//         }

//         return ResponseEntity.ok(dashboardService.getRegistrationsByWeek(range));
//     }
// }