package com.fellah.backend.repository;

import com.fellah.backend.model.Utilisateur;
import com.fellah.backend.model.enums.Role;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Repository
public interface UtilisateurRepository extends JpaRepository<Utilisateur, Long> {

    // ─── Requêtes existantes ──────────────────────────────────────────────────

    Optional<Utilisateur> findByEmail(String email);
    Optional<Utilisateur> findByTelephone(String telephone);
    boolean existsByEmail(String email);
    boolean existsByTelephone(String telephone);
    List<Utilisateur> findByRole(Role role);
    List<Utilisateur> findByNomContainingIgnoreCase(String nom);
    List<Utilisateur> findByActifTrue();
    List<Utilisateur> findByActifFalse();
    List<Utilisateur> findByRoleAndActifTrue(Role role);
    long countByRole(Role role);

    @Modifying
    @Transactional
    @Query("UPDATE Utilisateur u SET u.actif = false WHERE u.id = :id")
    void desactiverUtilisateur(@Param("id") Long id);

    @Modifying
    @Transactional
    @Query("UPDATE Utilisateur u SET u.actif = true WHERE u.id = :id")
    void activerUtilisateur(@Param("id") Long id);

    @Query("SELECT u FROM Utilisateur u WHERE u.email = :login OR u.telephone = :login")
    Optional<Utilisateur> findByEmailOrTelephone(@Param("login") String login);

    @Query("SELECT u FROM Utilisateur u WHERE u.role = 'FELLAH' AND u.localisation IS NOT NULL")
    List<Utilisateur> findFellahsWithLocalisation();

    @Query("SELECT u.id, u.nom, u.email, u.role FROM Utilisateur u WHERE u.actif = true")
    List<Object[]> findActiveUsersSummary();

    // ─── Dashboard — croissance mensuelle ────────────────────────────────────

    long countByDateCreationAfter(LocalDateTime after);
    long countByDateCreationBetween(LocalDateTime from, LocalDateTime to);

    @Query(
        value = """
            SELECT DATE_TRUNC('week', date_creation) AS semaine,
                   COUNT(*)                          AS total
            FROM utilisateur
            WHERE date_creation >= :from
            GROUP BY semaine
            ORDER BY semaine
            """,
        nativeQuery = true
    )
    List<Object[]> countByWeekNative(@Param("from") LocalDateTime from);

    // ─── Admin — liste paginée avec filtres ──────────────────────────────────

    /**
     * Recherche paginée avec filtres combinables :
     *  - search : correspond à nom OU email (insensible à la casse)
     *  - actif   : true → ACTIVE, false → SUSPENDED, null → tous
     *
     * Appelé par AdminUserService#listUsers().
     */
    @Query("""
        SELECT u FROM Utilisateur u
        WHERE (
            :search IS NULL
            OR LOWER(u.nom)   LIKE LOWER(CONCAT('%', :search, '%'))
            OR LOWER(u.email) LIKE LOWER(CONCAT('%', :search, '%'))
            OR u.telephone    LIKE CONCAT('%', :search, '%')
        )
        AND (:actif IS NULL OR u.actif = :actif)
        ORDER BY u.dateCreation DESC
        """)
    Page<Utilisateur> findByAdminFilters(
            @Param("search") String  search,
            @Param("actif")  Boolean actif,
            Pageable                 pageable
    );

    /**
     * Surcharge sans filtre texte — liste brute paginée par statut.
     * Utilisée quand search est vide mais status est renseigné.
     */
    @Query("""
        SELECT u FROM Utilisateur u
        WHERE (:actif IS NULL OR u.actif = :actif)
        ORDER BY u.dateCreation DESC
        """)
    Page<Utilisateur> findByActif(
            @Param("actif") Boolean actif,
            Pageable                pageable
    );

    @Query("""
        SELECT u FROM Utilisateur u
        WHERE LOWER(u.nom) LIKE LOWER(CONCAT('%', :query, '%'))
        OR LOWER(u.email) LIKE LOWER(CONCAT('%', :query, '%'))
        OR u.telephone LIKE CONCAT('%', :query, '%')
        ORDER BY u.dateCreation DESC
        """)
    Page<Utilisateur> searchAdmin(@Param("query") String query, Pageable pageable);
}



















// package com.fellah.backend.repository;

// import com.fellah.backend.model.Utilisateur;
// import com.fellah.backend.model.enums.Role;
// import org.springframework.data.jpa.repository.JpaRepository;
// import org.springframework.data.jpa.repository.Modifying;
// import org.springframework.data.jpa.repository.Query;
// import org.springframework.data.repository.query.Param;
// import org.springframework.stereotype.Repository;
// import org.springframework.transaction.annotation.Transactional;

// import java.time.LocalDateTime;
// import java.util.List;
// import java.util.Optional;

// @Repository
// public interface UtilisateurRepository extends JpaRepository<Utilisateur, Long> {

//     // ─── Requêtes existantes ──────────────────────────────────────────────────

//     Optional<Utilisateur> findByEmail(String email);
//     Optional<Utilisateur> findByTelephone(String telephone);
//     boolean existsByEmail(String email);
//     boolean existsByTelephone(String telephone);
//     List<Utilisateur> findByRole(Role role);
//     List<Utilisateur> findByNomContainingIgnoreCase(String nom);
//     List<Utilisateur> findByActifTrue();
//     List<Utilisateur> findByActifFalse();
//     List<Utilisateur> findByRoleAndActifTrue(Role role);
//     long countByRole(Role role);

//     @Modifying
//     @Transactional
//     @Query("UPDATE Utilisateur u SET u.actif = false WHERE u.id = :id")
//     void desactiverUtilisateur(@Param("id") Long id);

//     @Modifying
//     @Transactional
//     @Query("UPDATE Utilisateur u SET u.actif = true WHERE u.id = :id")
//     void activerUtilisateur(@Param("id") Long id);

//     @Query("SELECT u FROM Utilisateur u WHERE u.email = :login OR u.telephone = :login")
//     Optional<Utilisateur> findByEmailOrTelephone(@Param("login") String login);

//     @Query("SELECT u FROM Utilisateur u WHERE u.role = 'FELLAH' AND u.localisation IS NOT NULL")
//     List<Utilisateur> findFellahsWithLocalisation();

//     @Query("SELECT u.id, u.nom, u.email, u.role FROM Utilisateur u WHERE u.actif = true")
//     List<Object[]> findActiveUsersSummary();

//     // ─── Dashboard — KPI inscrits + croissance ────────────────────────────────

//     /**
//      * Compte les utilisateurs créés après une date donnée.
//      * Sert à calculer la variation mensuelle du KPI "Utilisateurs inscrits".
//      */
//     long countByDateCreationAfter(LocalDateTime after);

//     /**
//      * Compte les utilisateurs créés dans un intervalle donné.
//      */
//     long countByDateCreationBetween(LocalDateTime from, LocalDateTime to);

//     // ─── Dashboard — Graphique "Inscriptions par semaine" ────────────────────

//     /**
//      * Agrège le nombre d'inscriptions par semaine ISO sur la période donnée.
//      * Retourne des lignes [semaine_debut (LocalDate), count (Long)].
//      *
//      * Requête native PostgreSQL — DATE_TRUNC('week', ...) aligne sur lundi.
//      */
//     @Query(
//         value = """
//             SELECT DATE_TRUNC('week', date_creation) AS semaine,
//                    COUNT(*)                          AS total
//             FROM utilisateur
//             WHERE date_creation >= :from
//             GROUP BY semaine
//             ORDER BY semaine
//             """,
//         nativeQuery = true
//     )
//     List<Object[]> countByWeekNative(@Param("from") LocalDateTime from);
// }

















// package com.fellah.backend.repository;

// import com.fellah.backend.model.Utilisateur;
// import com.fellah.backend.model.enums.Role;
// import org.springframework.data.jpa.repository.JpaRepository;
// import org.springframework.data.jpa.repository.Modifying;
// import org.springframework.data.jpa.repository.Query;
// import org.springframework.data.repository.query.Param;
// import org.springframework.stereotype.Repository;
// import org.springframework.transaction.annotation.Transactional;

// import java.util.List;
// import java.util.Optional;

// @Repository
// public interface UtilisateurRepository extends JpaRepository<Utilisateur, Long> {
    
//     // Recherche par email
//     Optional<Utilisateur> findByEmail(String email);
    
//     // Recherche par téléphone
//     Optional<Utilisateur> findByTelephone(String telephone);
    
//     // Vérifier l'existence
//     boolean existsByEmail(String email);
    
//     boolean existsByTelephone(String telephone);
    
//     // Recherche par rôle
//     List<Utilisateur> findByRole(Role role);
    
//     // Recherche par nom (contient)
//     List<Utilisateur> findByNomContainingIgnoreCase(String nom);
    
//     // Recherche des utilisateurs actifs
//     List<Utilisateur> findByActifTrue();
    
//     // Recherche des utilisateurs inactifs
//     List<Utilisateur> findByActifFalse();
    
//     // Recherche par rôle et actif
//     List<Utilisateur> findByRoleAndActifTrue(Role role);
    
//     // Compter par rôle
//     long countByRole(Role role);
    
//     // Désactiver un utilisateur
//     @Modifying
//     @Transactional
//     @Query("UPDATE Utilisateur u SET u.actif = false WHERE u.id = :id")
//     void desactiverUtilisateur(@Param("id") Long id);
    
//     // Activer un utilisateur
//     @Modifying
//     @Transactional
//     @Query("UPDATE Utilisateur u SET u.actif = true WHERE u.id = :id")
//     void activerUtilisateur(@Param("id") Long id);
    
//     // Recherche par email ou téléphone (pour login)
//     @Query("SELECT u FROM Utilisateur u WHERE u.email = :login OR u.telephone = :login")
//     Optional<Utilisateur> findByEmailOrTelephone(@Param("login") String login);
    
//     // Recherche des fellahs avec leur localisation
//     @Query("SELECT u FROM Utilisateur u WHERE u.role = 'FELLAH' AND u.localisation IS NOT NULL")
//     List<Utilisateur> findFellahsWithLocalisation();
    
//     // Recherche avec projection (seulement ID, nom, email)
//     @Query("SELECT u.id, u.nom, u.email, u.role FROM Utilisateur u WHERE u.actif = true")
//     List<Object[]> findActiveUsersSummary();
// }
