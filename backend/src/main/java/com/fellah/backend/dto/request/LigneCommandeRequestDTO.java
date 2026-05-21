// LigneCommandeRequestDTO.java
package com.fellah.backend.dto.request;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class LigneCommandeRequestDTO {
    private Long produitId;
    private Integer quantite;
}