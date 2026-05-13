package com.fellah.backend.Repository;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;

import com.fellah.backend.model.PhotoProduit;

public interface PhotoProduitRepository extends JpaRepository<PhotoProduit, Long> {
    List<PhotoProduit> findByProduitId(Long produitId);
    void deleteByProduitId(Long produitId);
}