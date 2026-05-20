package com.fellah.backend.model.enums;

/**
 * Types de notifications destinées au tableau de bord admin.
 * Distinct de {@link TypeNotif} qui sert aux push/SMS envoyés aux utilisateurs.
 *
 * ORDER  → nouvelle commande créée ou changement de statut notable
 * REPORT → nouveau signalement soumis par un utilisateur
 */
public enum TypeNotifAdmin {
    ORDER,
    REPORT
}