package com.fellah.backend.repository;

import com.fellah.backend.model.Utilisateur;
import com.fellah.backend.model.enums.Role;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;

@Repository
public interface UtilisateurRepository extends JpaRepository<Utilisateur, Long> {
    
    // Recherche par email
    Optional<Utilisateur> findByEmail(String email);
    
    // Recherche par téléphone
    Optional<Utilisateur> findByTelephone(String telephone);
    
    // Vérifier l'existence
    boolean existsByEmail(String email);
    
    boolean existsByTelephone(String telephone);
    
    // Recherche par rôle
    List<Utilisateur> findByRole(Role role);
    
    // Recherche par nom (contient)
    List<Utilisateur> findByNomContainingIgnoreCase(String nom);
    
    // Recherche des utilisateurs actifs
    List<Utilisateur> findByActifTrue();
    
    // Recherche des utilisateurs inactifs
    List<Utilisateur> findByActifFalse();
    
    // Recherche par rôle et actif
    List<Utilisateur> findByRoleAndActifTrue(Role role);
    
    // Compter par rôle
    long countByRole(Role role);
    
    // Désactiver un utilisateur
    @Modifying
    @Transactional
    @Query("UPDATE Utilisateur u SET u.actif = false WHERE u.id = :id")
    void desactiverUtilisateur(@Param("id") Long id);
    
    // Activer un utilisateur
    @Modifying
    @Transactional
    @Query("UPDATE Utilisateur u SET u.actif = true WHERE u.id = :id")
    void activerUtilisateur(@Param("id") Long id);
    
    // Recherche par email ou téléphone (pour login)
    @Query("SELECT u FROM Utilisateur u WHERE u.email = :login OR u.telephone = :login")
    Optional<Utilisateur> findByEmailOrTelephone(@Param("login") String login);
    
    // Recherche des fellahs avec leur localisation
    @Query("SELECT u FROM Utilisateur u WHERE u.role = 'FELLAH' AND u.localisation IS NOT NULL")
    List<Utilisateur> findFellahsWithLocalisation();
    
    // Recherche avec projection (seulement ID, nom, email)
    @Query("SELECT u.id, u.nom, u.email, u.role FROM Utilisateur u WHERE u.actif = true")
    List<Object[]> findActiveUsersSummary();
}