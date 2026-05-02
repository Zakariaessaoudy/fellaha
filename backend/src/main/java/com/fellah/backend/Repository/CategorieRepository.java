package com.fellah.backend.Repository;

import org.springframework.data.jpa.repository.JpaRepository;

import com.fellah.backend.model.Categorie;

public interface CategorieRepository extends JpaRepository<Categorie, Long> {
    boolean existsByNom(String nom);
}