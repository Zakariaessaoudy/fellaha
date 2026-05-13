// ProduitRequestDTO.java
package com.fellah.backend.dto.request;

import com.fellah.backend.model.enums.Unite;
import lombok.Getter;
import lombok.Setter;
import java.math.BigDecimal;

@Getter @Setter
public class ProduitRequestDTO {
    private String nom;
    private String description;
    private BigDecimal prix;
    private Unite unite;
    private Integer quantiteDisponible;
    private Long categorieId;
}