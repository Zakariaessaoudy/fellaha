package com.fellah.backend.service;

import com.fellah.backend.dto.response.dashboard.NotificationsResponse;
import com.fellah.backend.dto.response.dashboard.NotificationsResponse.NotificationItem;
import com.fellah.backend.dto.response.dashboard.RecentOrdersResponse;
import com.fellah.backend.dto.response.dashboard.RecentOrdersResponse.OrderItem;
import com.fellah.backend.dto.response.dashboard.RecentOrdersResponse.PartyRef;
import com.fellah.backend.model.Commande;
import com.fellah.backend.model.Notification;
import com.fellah.backend.model.enums.StatutCommande;
import com.fellah.backend.model.enums.StatutNotif;
import com.fellah.backend.model.enums.TypeNotif;
import com.fellah.backend.repository.CommandeRepository;
import com.fellah.backend.repository.NotificationRepository;
import com.fellah.backend.repository.UtilisateurRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Slf4j
@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class RecentOrdersService {

    /** Limite maximale autorisée pour éviter les abus sur le param ?limit */
    private static final int MAX_RECENT_ORDERS_LIMIT = 50;

    /** Nombre de notifications renvoyées au dropdown */
    private static final int NOTIFICATIONS_LIMIT = 20;

    private final CommandeRepository     commandeRepository;
    private final NotificationRepository notificationRepository;
    private final UtilisateurRepository  utilisateurRepository;

    // =========================================================================
    // 1. GET /api/admin/dashboard/recent-orders?limit=10
    // =========================================================================

    /**
     * Retourne les {@code limit} commandes les plus récentes toutes catégories
     * confondues, triées par date de création décroissante.
     *
     * @param limit nombre de commandes souhaitées (1–50)
     */
    public RecentOrdersResponse getRecentOrders(int limit) {
        int safeLimit = Math.min(Math.max(limit, 1), MAX_RECENT_ORDERS_LIMIT);

        PageRequest page = PageRequest.of(
                0, safeLimit,
                Sort.by(Sort.Direction.DESC, "dateCreation")
        );

        List<Commande> commandes = commandeRepository.findAll(page).getContent();

        List<OrderItem> items = commandes.stream()
                .map(this::toOrderItem)
                .toList();

        return new RecentOrdersResponse(items, items.size());
    }

    // =========================================================================
    // 2. GET /api/admin/dashboard/notifications
    // =========================================================================

    /**
     * Retourne les dernières notifications destinées à l'admin connecté,
     * avec le nombre de non-lues pour le badge de la cloche.
     *
     * @param adminId id de l'utilisateur ADMIN extrait du JWT
     */
    public NotificationsResponse getNotifications(Long adminId) {

        // Récupère les N dernières notifications de l'admin
        PageRequest page = PageRequest.ofSize(NOTIFICATIONS_LIMIT);
        List<Notification> notifications =
                notificationRepository.findAdminNotifications(adminId, page);

        // Compte les non-lues (statut EN_ATTENTE = non-lu par convention)
        long unreadCount = notificationRepository.countUnreadByAdmin(adminId);

        List<NotificationItem> items = notifications.stream()
                .map(this::toNotificationItem)
                .toList();

        return new NotificationsResponse((int) unreadCount, items);
    }

    // =========================================================================
    // MAPPING PRIVÉ — Commande → OrderItem
    // =========================================================================

    private OrderItem toOrderItem(Commande c) {
        PartyRef client = new PartyRef(
                c.getClient().getId(),
                c.getClient().getNom()
        );
        PartyRef farmer = new PartyRef(
                c.getFellah().getId(),
                c.getFellah().getNom()
        );
        return new OrderItem(
                c.getNumero(),
                client,
                farmer,
                c.getMontantTotal().doubleValue(),
                "MAD",
                mapStatutCommande(c.getStatut()),
                c.getDateCreation()
        );
    }

    /**
     * Convertit les statuts internes (français) vers les statuts API admin (anglais).
     *
     * <pre>
     * EN_ATTENTE → PENDING
     * ACCEPTEE   → CONFIRMED
     * EXPEDIEE   → CONFIRMED  (pas de statut intermédiaire dans le contrat admin)
     * LIVREE     → DELIVERED
     * REFUSEE    → CANCELLED
     * ANNULEE    → CANCELLED
     * </pre>
     */
    private String mapStatutCommande(StatutCommande statut) {
        return switch (statut) {
            case EN_ATTENTE          -> "PENDING";
            case ACCEPTEE, EXPEDIEE  -> "CONFIRMED";
            case LIVREE              -> "DELIVERED";
            case REFUSEE, ANNULEE    -> "CANCELLED";
        };
    }

    // =========================================================================
    // MAPPING PRIVÉ — Notification → NotificationItem
    // =========================================================================

    private NotificationItem toNotificationItem(Notification n) {
        String  apiType   = mapTypeNotif(n.getType());
        String  title     = resolveTitle(n.getType(), n.getCommande() != null
                ? n.getCommande().getNumero() : null);
        boolean isRead    = n.getStatut() != StatutNotif.EN_ATTENTE;

        return new NotificationItem(
                n.getId(),
                apiType,
                title,
                n.getMessage(),
                isRead,
                n.getDateEnvoi()
        );
    }

    /**
     * Convertit {@link TypeNotif} vers les types API admin :
     * "ORDER" | "REPORT" | "SYSTEM"
     *
     * Note : REPORT n'existe pas encore dans TypeNotif — prévu pour
     * la partie 8 (Signalements). Ajoutez NOUVEAU_SIGNALEMENT à l'enum
     * et complétez ce switch à ce moment-là.
     */
    private String mapTypeNotif(TypeNotif type) {
        return switch (type) {
            case NOUVELLE_COMMANDE,
                 COMMANDE_ACCEPTEE,
                 COMMANDE_REFUSEE,
                 COMMANDE_EXPEDIEE,
                 COMMANDE_LIVREE,
                 COMMANDE_ANNULEE -> "ORDER";
            case OTP              -> "SYSTEM";
            // Cas futur : NOUVEAU_SIGNALEMENT -> "REPORT"
        };
    }

    /**
     * Génère un titre lisible à partir du type de notification.
     *
     * @param type          type de la notification
     * @param orderNumero   numéro de commande si disponible (ex. "FE-8925")
     */
    private String resolveTitle(TypeNotif type, String orderNumero) {
        String ref = orderNumero != null ? " " + orderNumero : "";
        return switch (type) {
            case NOUVELLE_COMMANDE  -> "Nouvelle commande" + ref;
            case COMMANDE_ACCEPTEE  -> "Commande acceptée" + ref;
            case COMMANDE_REFUSEE   -> "Commande refusée" + ref;
            case COMMANDE_EXPEDIEE  -> "Commande expédiée" + ref;
            case COMMANDE_LIVREE    -> "Commande livrée" + ref;
            case COMMANDE_ANNULEE   -> "Commande annulée" + ref;
            case OTP                -> "Code de vérification";
        };
    }
}