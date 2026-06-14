package com.fellah.backend.dto.response.dashboard;

/**
 * Réponse de GET /api/admin/dashboard/overview
 *
 * {
 *   "cards": {
 *     "registeredUsers": { "value": 1247, "changePercent": 12, "changeDirection": "UP" },
 *     "ordersToday":     { "value": 89,   "label": "Aujourd'hui" },
 *     "activeProducts":  { "value": 342 },
 *     "averageRating":   { "value": 4.6,  "scale": 5 }
 *   }
 * }
 */
public record OverviewResponse(Cards cards) {

    public record Cards(
            RegisteredUsersCard registeredUsers,
            OrdersTodayCard     ordersToday,
            ActiveProductsCard  activeProducts,
            AverageRatingCard   averageRating
    ) {}

    /** KPI utilisateurs inscrits + croissance vs mois précédent */
    public record RegisteredUsersCard(
            long   value,
            int    changePercent,
            String changeDirection   // "UP" | "DOWN" | "STABLE"
    ) {}

    /** KPI commandes du jour */
    public record OrdersTodayCard(
            long   value,
            String label             // "Aujourd'hui"
    ) {}

    /** KPI produits actifs */
    public record ActiveProductsCard(long value) {}

    /** KPI note moyenne globale (sur 5) */
    public record AverageRatingCard(
            double value,
            int    scale             // 5
    ) {}
}