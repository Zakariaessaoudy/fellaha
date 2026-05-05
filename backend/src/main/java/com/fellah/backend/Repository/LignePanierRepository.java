// LignePanierRepository.java
package com.fellah.backend.Repository;

import com.fellah.backend.model.LignePanier;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;
import java.util.List;

public interface LignePanierRepository extends JpaRepository<LignePanier, Long> {
    Optional<LignePanier> findByPanierIdAndProduitId(Long panierId, Long produitId);
    List<LignePanier> findByPanierId(Long panierId);
    void deleteByPanierId(Long panierId);
}