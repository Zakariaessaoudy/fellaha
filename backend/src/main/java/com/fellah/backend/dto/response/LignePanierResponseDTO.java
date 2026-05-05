package com.fellah.backend.dto.response;

import lombok.Builder;
import lombok.Getter;
import lombok.Setter;
import java.math.BigDecimal;

@Getter @Setter @Builder
public class LignePanierResponseDTO {
    private Long id;
    private Long produitId;
    private String nomProduit;
    private String photoPrincipale;
    private BigDecimal prixUnitaire;
    private Integer quantite;        // ✅ remettre
    private BigDecimal sousTotal;    // ✅ remettre
}