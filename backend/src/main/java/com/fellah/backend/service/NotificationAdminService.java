package com.fellah.backend.service;

import com.fellah.backend.model.NotificationAdmin;
import com.fellah.backend.repository.NotificationAdminRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Service dédié aux notifications de la cloche admin.
 * <p>
 * Ce service est appelé depuis d'autres services métier
 * (ex. {@link CommandeService}) pour créer les entrées au fil des événements.
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class NotificationAdminService {

    private final NotificationAdminRepository notificationAdminRepository;

    // ─── Création ─────────────────────────────────────────────────────────────

    /**
     * Crée une notification admin lors de la création d'une nouvelle commande.
     * À appeler dans {@link CommandeService#creerDepuisPanier} après persist.
     *
     * @param numero     numéro de commande (ex. "FE-8925")
     * @param commandeId id de la commande persistée
     */
    @Transactional
    public void notifierNouvelleCommande(String numero, Long commandeId) {
        NotificationAdmin notif = NotificationAdmin.pourCommande(numero, commandeId);
        notificationAdminRepository.save(notif);
        log.info("Notification admin créée — nouvelle commande : {}", numero);
    }

    /**
     * Crée une notification admin lors de la soumission d'un signalement.
     *
     * @param signalementId id du signalement persisté
     */
    @Transactional
    public void notifierNouveauSignalement(Long signalementId) {
        NotificationAdmin notif = NotificationAdmin.pourSignalement(signalementId);
        notificationAdminRepository.save(notif);
        log.info("Notification admin créée — signalement id={}", signalementId);
    }

    // ─── Lecture ──────────────────────────────────────────────────────────────

    /** Marque toutes les notifications non lues comme lues. */
    @Transactional
    public int markAllAsRead() {
        int updated = notificationAdminRepository.markAllAsRead();
        log.info("{} notification(s) admin marquée(s) lue(s)", updated);
        return updated;
    }

    /** Marque une notification spécifique comme lue. */
    @Transactional
    public void markAsRead(Long id) {
        notificationAdminRepository.markAsRead(id);
    }
}