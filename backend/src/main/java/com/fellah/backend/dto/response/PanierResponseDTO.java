// PanierResponseDTO.java
package com.fellah.backend.dto.response;

import lombok.Builder;
import lombok.Getter;
import lombok.Setter;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

@Getter @Setter @Builder
public class PanierResponseDTO {
    private Long id;
       private Long clientId;        
    private String nomClient;
    private List<LignePanierResponseDTO> lignes;
    private BigDecimal total;
    private Integer nombreArticles;
    private LocalDateTime dateModification;
}