package com.fellah.backend.dto.response.dashboard;

import java.time.LocalDateTime;
import java.util.List;

/**
 * Réponse de GET /api/admin/dashboard/notifications
 *
 * {
 *   "unreadCount": 3,
 *   "items": [
 *     {
 *       "id":      1,
 *       "type":    "ORDER",
 *       "title":   "Nouvelle commande",
 *       "message": "La commande FE-8925 vient d'être créée.",
 *       "read":    false,
 *       "createdAt": "2026-05-11T12:30:00Z"
 *     }
 *   ]
 * }
 */
public record NotificationsResponse(
        long                   unreadCount,
        List<NotificationItem> items
) {

    public record NotificationItem(
            Long          id,
            String        type,        // "ORDER" | "REPORT"
            String        title,
            String        message,
            boolean       read,
            LocalDateTime createdAt
    ) {}
}






















// package com.fellah.backend.dto.response.dashboard;

// import java.time.LocalDateTime;
// import java.util.List;

// /**
//  * Réponse de GET /api/admin/dashboard/notifications
//  *
//  * {
//  *   "unreadCount": 3,
//  *   "items": [
//  *     {
//  *       "id": 1,
//  *       "type":      "ORDER",
//  *       "title":     "Nouvelle commande",
//  *       "message":   "La commande FE-8925 vient d'être créée.",
//  *       "read":      false,
//  *       "createdAt": "2026-05-11T12:30:00Z"
//  *     }
//  *   ]
//  * }
//  *
//  * Types possibles : "ORDER" | "REPORT" | "SYSTEM"
//  */
// public record NotificationsResponse(
//         int                    unreadCount,
//         List<NotificationItem> items
// ) {

//     /** Un élément du dropdown de notifications */
//     public record NotificationItem(
//             Long          id,
//             String        type,       // ORDER | REPORT | SYSTEM
//             String        title,
//             String        message,
//             boolean       read,
//             LocalDateTime createdAt
//     ) {}
// }