package com.fellah.backend.repository;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import com.fellah.backend.model.Produit;
import com.fellah.backend.model.enums.*;;

public interface ProduitRepository extends JpaRepository<Produit, Long> {

    Page<Produit> findByStatut(StatutProduit statut, org.springframework.data.domain.Pageable pageable);

    Page<Produit> findByFellahIdAndStatut(Long fellahId, StatutProduit statut, Pageable pageable);

    Page<Produit> findByCategorieIdAndStatut(Long categorieId, StatutProduit statut, Pageable pageable);

  @Query("""
    SELECT p FROM Produit p 
    WHERE p.statut = 'ACTIF'
    AND (:nom IS NULL OR LOWER(p.nom) LIKE LOWER(CONCAT('%', CAST(:nom AS string), '%')))
    AND (:categorieId IS NULL OR p.categorie.id = :categorieId)
    AND (:prixMin IS NULL OR p.prix >= :prixMin)
    AND (:prixMax IS NULL OR p.prix <= :prixMax)
    AND (:localisation IS NULL OR LOWER(p.fellah.localisation) LIKE LOWER(CONCAT('%', CAST(:localisation AS string), '%')))
    """)
Page<Produit> rechercher(
    @Param("nom") String nom,
    @Param("categorieId") Long categorieId,
    @Param("prixMin") Double prixMin,
    @Param("prixMax") Double prixMax,
    @Param("localisation") String localisation,
    Pageable pageable
);
}