package com.fellah.backend.repository;

import com.fellah.backend.model.Notification;
import com.fellah.backend.model.enums.StatutNotif;
import com.fellah.backend.model.enums.TypeNotif;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Repository
public interface NotificationRepository extends JpaRepository<Notification, Long> {

    // ─── App mobile — requêtes existantes ────────────────────────────────────

    List<Notification> findByDestinataireIdOrderByDateEnvoiDesc(Long destinataireId);

    List<Notification> findByDestinataireIdAndStatut(Long destinataireId, StatutNotif statut);

    long countByDestinataireIdAndStatut(Long destinataireId, StatutNotif statut);

    // ─── Dashboard admin — notifications du panneau ───────────────────────────

    /**
     * Récupère les N dernières notifications destinées à l'admin,
     * triées par date décroissante.
     *
     * La convention "non-lu" = {@link StatutNotif#EN_ATTENTE}.
     * Si le modèle Notification est enrichi d'un champ {@code lu} (boolean)
     * dans une future évolution, cette requête devra être adaptée.
     *
     * @param destinataireId id de l'utilisateur ADMIN
     * @param pageable       Pageable.ofSize(limit) pour borner le résultat
     */
    @Query("""
        SELECT n FROM Notification n
        WHERE n.destinataire.id = :adminId
        ORDER BY n.dateEnvoi DESC
        """)
    List<Notification> findAdminNotifications(
            @Param("adminId") Long adminId,
            Pageable pageable
    );

    /**
     * Compte les notifications non-lues de l'admin.
     * "Non-lu" = statut EN_ATTENTE (voir convention ci-dessus).
     */
    @Query("""
        SELECT COUNT(n) FROM Notification n
        WHERE n.destinataire.id = :adminId
          AND n.statut = com.fellah.backend.model.enums.StatutNotif.EN_ATTENTE
        """)
    long countUnreadByAdmin(@Param("adminId") Long adminId);

    /**
     * Marque une notification comme lue (statut → ENVOYE)
     * depuis le dashboard admin.
     */
    @Modifying
    @Transactional
    @Query("""
        UPDATE Notification n
        SET n.statut = com.fellah.backend.model.enums.StatutNotif.ENVOYE
        WHERE n.id = :id
          AND n.destinataire.id = :adminId
        """)
    int markAsRead(@Param("id") Long id, @Param("adminId") Long adminId);

    /**
     * Marque toutes les notifications admin comme lues.
     */
    @Modifying
    @Transactional
    @Query("""
        UPDATE Notification n
        SET n.statut = com.fellah.backend.model.enums.StatutNotif.ENVOYE
        WHERE n.destinataire.id = :adminId
          AND n.statut = com.fellah.backend.model.enums.StatutNotif.EN_ATTENTE
        """)
    int markAllAsRead(@Param("adminId") Long adminId);

    // ─── Requêtes communes ────────────────────────────────────────────────────

    List<Notification> findByType(TypeNotif type);
}