// CommandeRepository.java
package com.fellah.backend.repository;

import com.fellah.backend.model.Commande;
import com.fellah.backend.model.enums.StatutCommande;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface CommandeRepository extends JpaRepository<Commande, Long> {
    Page<Commande> findByClientId(Long clientId, Pageable pageable);
    Page<Commande> findByFellahId(Long fellahId, Pageable pageable);
    Page<Commande> findByClientIdAndStatut(Long clientId, StatutCommande statut, Pageable pageable);
    Page<Commande> findByFellahIdAndStatut(Long fellahId, StatutCommande statut, Pageable pageable);
    Optional<Commande> findByNumero(String numero);
    long countByFellahIdAndStatut(Long fellahId, StatutCommande statut);
}