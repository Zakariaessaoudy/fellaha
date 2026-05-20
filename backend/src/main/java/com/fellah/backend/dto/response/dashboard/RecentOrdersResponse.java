package com.fellah.backend.dto.response.dashboard;

import java.time.LocalDateTime;
import java.util.List;

/**
 * Réponse de GET /api/admin/dashboard/recent-orders?limit=10
 *
 * {
 *   "items": [
 *     {
 *       "id": "FE-8921",
 *       "client":  { "id": 101, "name": "Amine Benani" },
 *       "farmer":  { "id": 501, "name": "Ferme Souss"  },
 *       "amount":    450,
 *       "currency": "MAD",
 *       "status":  "DELIVERED",
 *       "createdAt": "2026-05-11T10:15:00Z"
 *     }
 *   ],
 *   "total": 10
 * }
 */
public record RecentOrdersResponse(
        List<OrderItem> items,
        int             total
) {

    public record OrderItem(
            String        id,
            PartyRef      client,
            PartyRef      farmer,
            double        amount,
            String        currency,
            String        status,      // PENDING | CONFIRMED | DELIVERED | CANCELLED
            LocalDateTime createdAt
    ) {}

    /** Référence légère client ou fellah */
    public record PersonRef(Long id, String name) {}

    /** Référence légère client ou agriculteur (id + nom) */
    public record PartyRef(Long id, String name) {}


}

















// package com.fellah.backend.dto.response.dashboard;

// import java.time.LocalDateTime;
// import java.util.List;

// /**
//  * Réponse de GET /api/admin/dashboard/recent-orders?limit=10
//  *
//  * {
//  *   "items": [
//  *     {
//  *       "id": "FE-8921",
//  *       "client":  { "id": 101, "name": "Amine Benani" },
//  *       "farmer":  { "id": 501, "name": "Ferme Souss" },
//  *       "amount":  450,
//  *       "currency":"MAD",
//  *       "status":  "DELIVERED",
//  *       "createdAt":"2026-05-11T10:15:00Z"
//  *     }
//  *   ],
//  *   "total": 10
//  * }
//  */
// public record RecentOrdersResponse(
//         List<OrderItem> items,
//         int             total
// ) {

//     /** Une ligne du tableau "Dernières commandes" */
//     public record OrderItem(
//             String        id,          // numéro de commande (ex. FE-8921)
//             PersonRef     client,
//             PersonRef     farmer,
//             double        amount,
//             String        currency,    // toujours "MAD"
//             String        status,      // PENDING | CONFIRMED | DELIVERED | CANCELLED
//             LocalDateTime createdAt
//     ) {}

//     /** Référence légère client ou fellah */
//     public record PersonRef(Long id, String name) {}
// }