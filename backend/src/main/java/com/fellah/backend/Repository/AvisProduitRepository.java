package com.fellah.backend.repository;

import com.fellah.backend.model.AvisProduit;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

@Repository
public interface AvisProduitRepository extends JpaRepository<AvisProduit, Long> {

    /**
     * Calcule la note moyenne globale de tous les avis produits.
     * Retourne null si aucun avis n'existe encore.
     */
    @Query("SELECT AVG(a.note) FROM AvisProduit a")
    Double averageNote();

    /** Nombre d'avis pour un produit donné. */
    long countByProduitId(Long produitId);

    /** Note moyenne d'un produit spécifique. */
    @Query("SELECT AVG(a.note) FROM AvisProduit a WHERE a.produit.id = :produitId")
    Double averageNoteByProduitId(Long produitId);
}