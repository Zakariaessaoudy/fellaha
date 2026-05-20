package com.fellah.backend.repository;

import com.fellah.backend.model.NotificationAdmin;
import com.fellah.backend.model.enums.TypeNotifAdmin;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Repository
public interface NotificationAdminRepository extends JpaRepository<NotificationAdmin, Long> {

    /**
     * Récupère les N dernières notifications, toutes lues ou non.
     * Utilisé par GET /api/admin/dashboard/notifications.
     */
    List<NotificationAdmin> findAllByOrderByDateCreationDesc(Pageable pageable);

    /**
     * Compte les notifications non lues — alimente le badge de la cloche.
     */
    long countByLuFalse();

    /**
     * Récupère uniquement les non lues, les plus récentes en premier.
     */
    List<NotificationAdmin> findByLuFalseOrderByDateCreationDesc();

    /**
     * Récupère les notifications d'un type donné.
     */
    Page<NotificationAdmin> findByTypeOrderByDateCreationDesc(TypeNotifAdmin type, Pageable pageable);

    Page<NotificationAdmin> findByTypeAndLuOrderByDateCreationDesc(TypeNotifAdmin type, boolean lu, Pageable pageable);

    /**
     * Marque toutes les notifications comme lues en une seule requête.
     * Appelé quand l'admin ouvre le dropdown.
     */
    @Modifying
    @Transactional
    @Query("UPDATE NotificationAdmin n SET n.lu = true WHERE n.lu = false")
    int markAllAsRead();

    /**
     * Marque une notification spécifique comme lue.
     */
    @Modifying
    @Transactional
    @Query("UPDATE NotificationAdmin n SET n.lu = true WHERE n.id = :id")
    int markAsRead(Long id);
}
