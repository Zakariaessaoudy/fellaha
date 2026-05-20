package com.fellah.backend.repository;

import com.fellah.backend.model.Commande;
import com.fellah.backend.model.enums.StatutCommande;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

public interface CommandeRepository extends JpaRepository<Commande, Long> {

    // ─── Requêtes existantes ──────────────────────────────────────────────────

    Page<Commande> findByClientId(Long clientId, Pageable pageable);
    Page<Commande> findByFellahId(Long fellahId, Pageable pageable);
    Page<Commande> findByClientIdAndStatut(Long clientId, StatutCommande statut, Pageable pageable);
    Page<Commande> findByFellahIdAndStatut(Long fellahId, StatutCommande statut, Pageable pageable);
    Optional<Commande> findByNumero(String numero);
    long countByFellahIdAndStatut(Long fellahId, StatutCommande statut);

    // ─── Dashboard — KPI ─────────────────────────────────────────────────────

    long countByDateCreationBetween(LocalDateTime from, LocalDateTime to);

    @Query(
        value = """
            SELECT CAST(date_creation AS date) AS jour, COUNT(*) AS total
            FROM commande
            WHERE date_creation >= :from
            GROUP BY jour
            ORDER BY jour
            """,
        nativeQuery = true
    )
    List<Object[]> countByDayNative(@Param("from") LocalDateTime from);

    @Query("""
        SELECT c.statut, COUNT(c)
        FROM Commande c
        WHERE c.dateCreation >= :from
        GROUP BY c.statut
        """)
    List<Object[]> countGroupByStatut(@Param("from") LocalDateTime from);

    @Query("""
        SELECT c.statut, COUNT(c)
        FROM Commande c
        GROUP BY c.statut
        """)
    List<Object[]> countGroupByStatutAll();

    @Query("SELECT COALESCE(SUM(c.montantTotal), 0) FROM Commande c")
    BigDecimal sumMontantTotal();

    // ─── Admin Users — stats par client ──────────────────────────────────────

    /**
     * Nombre total de commandes d'un client (tous statuts).
     * Utilisé dans GET /api/admin/users/{id}.
     */
    long countByClientId(Long clientId);

    /**
     * Montant total dépensé par un client (toutes commandes confondues).
     * Retourne 0 si aucune commande.
     * Utilisé dans GET /api/admin/users/{id}.
     */
    @Query("""
        SELECT COALESCE(SUM(c.montantTotal), 0)
        FROM Commande c
        WHERE c.client.id = :clientId
        """)
    BigDecimal sumMontantTotalByClientId(@Param("clientId") Long clientId);

    // ─── Admin Orders — liste paginée avec filtres ───────────────────────────

    /**
     * Liste paginée toutes commandes avec filtres optionnels statut + plage de dates.
     * Prévu pour GET /api/admin/orders (section 6).
     */
    @Query("""
        SELECT c FROM Commande c
        WHERE (:statut IS NULL OR c.statut = :statut)
        AND   (:from   IS NULL OR c.dateCreation >= :from)
        AND   (:to     IS NULL OR c.dateCreation <= :to)
        ORDER BY c.dateCreation DESC
        """)
    Page<Commande> findByAdminFilters(
            @Param("statut") StatutCommande statut,
            @Param("from")   LocalDateTime  from,
            @Param("to")     LocalDateTime  to,
            Pageable                        pageable
    );

    @Query("""
        SELECT c FROM Commande c
        WHERE LOWER(c.numero) LIKE LOWER(CONCAT('%', :query, '%'))
        OR LOWER(c.client.nom) LIKE LOWER(CONCAT('%', :query, '%'))
        OR LOWER(c.fellah.nom) LIKE LOWER(CONCAT('%', :query, '%'))
        ORDER BY c.dateCreation DESC
        """)
    Page<Commande> searchAdmin(@Param("query") String query, Pageable pageable);
}



















// package com.fellah.backend.repository;

// import com.fellah.backend.model.Commande;
// import com.fellah.backend.model.enums.StatutCommande;
// import org.springframework.data.domain.Page;
// import org.springframework.data.domain.Pageable;
// import org.springframework.data.jpa.repository.JpaRepository;
// import org.springframework.data.jpa.repository.Query;
// import org.springframework.data.repository.query.Param;

// import java.time.LocalDateTime;
// import java.util.List;
// import java.util.Optional;

// public interface CommandeRepository extends JpaRepository<Commande, Long> {

//     // ─── Requêtes existantes ──────────────────────────────────────────────────

//     Page<Commande> findByClientId(Long clientId, Pageable pageable);
//     Page<Commande> findByFellahId(Long fellahId, Pageable pageable);
//     Page<Commande> findByClientIdAndStatut(Long clientId, StatutCommande statut, Pageable pageable);
//     Page<Commande> findByFellahIdAndStatut(Long fellahId, StatutCommande statut, Pageable pageable);
//     Optional<Commande> findByNumero(String numero);
//     long countByFellahIdAndStatut(Long fellahId, StatutCommande statut);

//     // ─── Dashboard — KPI commandes du jour ───────────────────────────────────

//     /**
//      * Compte les commandes créées entre deux instants (borne incluse).
//      * Utilisé pour la carte "Commandes aujourd'hui".
//      */
//     long countByDateCreationBetween(LocalDateTime from, LocalDateTime to);

//     // ─── Dashboard — Graphique "Commandes par jour" ───────────────────────────

//     /**
//      * Agrège le nombre de commandes par jour sur la période donnée.
//      * Retourne des lignes [date_jour (LocalDate), count (Long)].
//      *
//      * Requête native PostgreSQL — utilise CAST pour extraire la date sans heure.
//      */
//     @Query(
//         value = """
//             SELECT CAST(date_creation AS date) AS jour,
//                    COUNT(*)                    AS total
//             FROM commande
//             WHERE date_creation >= :from
//             GROUP BY jour
//             ORDER BY jour
//             """,
//         nativeQuery = true
//     )
//     List<Object[]> countByDayNative(@Param("from") LocalDateTime from);

//     // ─── Dashboard — Stats agrégées (pour OrderStats) ────────────────────────

//     /**
//      * Nombre de commandes par statut depuis une date donnée.
//      * Retourne des lignes [statut (String), count (Long)].
//      */
//     @Query("""
//         SELECT c.statut, COUNT(c)
//         FROM Commande c
//         WHERE c.dateCreation >= :from
//         GROUP BY c.statut
//         """)
//     List<Object[]> countGroupByStatut(@Param("from") LocalDateTime from);

//     /**
//      * Somme du montant total de toutes les commandes.
//      */
//     @Query("SELECT COALESCE(SUM(c.montantTotal), 0) FROM Commande c")
//     java.math.BigDecimal sumMontantTotal();
// }











// // CommandeRepository.java
// package com.fellah.backend.repository;

// import com.fellah.backend.model.Commande;
// import com.fellah.backend.model.enums.StatutCommande;
// import org.springframework.data.domain.Page;
// import org.springframework.data.domain.Pageable;
// import org.springframework.data.jpa.repository.JpaRepository;

// import java.util.Optional;

// public interface CommandeRepository extends JpaRepository<Commande, Long> {
//     Page<Commande> findByClientId(Long clientId, Pageable pageable);
//     Page<Commande> findByFellahId(Long fellahId, Pageable pageable);
//     Page<Commande> findByClientIdAndStatut(Long clientId, StatutCommande statut, Pageable pageable);
//     Page<Commande> findByFellahIdAndStatut(Long fellahId, StatutCommande statut, Pageable pageable);
//     Optional<Commande> findByNumero(String numero);
//     long countByFellahIdAndStatut(Long fellahId, StatutCommande statut);
// }
