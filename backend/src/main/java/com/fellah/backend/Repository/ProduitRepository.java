package com.fellah.backend.Repository;

import org.springframework.boot.autoconfigure.data.web.SpringDataWebProperties.Pageable;
import org.springframework.data.domain.Page;
import org.springframework.data.jpa.repository.JpaRepository;

import com.fellah.backend.model.Produit;
import com.fellah.backend.model.enums.*;;

public interface ProduitRepository extends JpaRepository<Produit, Long> {

    Page<Produit> findByStatut(StatutProduit statut, Pageable pageable);

    Page<Produit> findByFellahIdAndStatut(Long fellahId, StatutProduit statut, Pageable pageable);

    Page<Produit> findByCategorieIdAndStatut(Long categorieId, StatutProduit statut, Pageable pageable);
}