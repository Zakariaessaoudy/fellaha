package com.fellah.backend.dto.response.dashboard;

import java.util.List;

/**
 * Réponse partagée pour les deux graphiques du dashboard :
 *  - GET /api/admin/dashboard/orders-by-day?range=7d|30d
 *  - GET /api/admin/dashboard/registrations-by-week?range=30d
 *
 * {
 *   "range": "7d",
 *   "series": [
 *     { "label": "LUN", "value": 24 },
 *     { "label": "MAR", "value": 38 },
 *     ...
 *   ]
 * }
 */
public record ChartResponse(
        String            range,
        List<SeriesPoint> series
) {

    /** Un point du graphique (label + valeur) */
    public record SeriesPoint(
            String label,
            long   value
    ) {}
}