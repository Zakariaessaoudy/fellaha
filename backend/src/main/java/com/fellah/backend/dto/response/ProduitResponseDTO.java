// ProduitResponseDTO.java
package com.fellah.backend.dto.response;


import com.fellah.backend.model.enums.StatutProduit;
import com.fellah.backend.model.enums.Unite;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

@Getter @Setter @Builder
public class ProduitResponseDTO {
    private Long id;
    private String nom;
    private String description;
    private BigDecimal prix;
    private Unite unite;
    private Integer quantiteDisponible;
    private StatutProduit statut;
    private LocalDateTime dateCreation;
    private Long fellahId;
    private String nomFellah;
    private Long categorieId;
    private String nomCategorie;
    private List<PhotoProduitResponseDTO> photos;
}