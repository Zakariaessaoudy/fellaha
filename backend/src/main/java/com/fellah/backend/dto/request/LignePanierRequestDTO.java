package com.fellah.backend.dto.request;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class LignePanierRequestDTO {
    private Long produitId;
    private Integer quantite = 1;  // ✅ 1 par défaut
}