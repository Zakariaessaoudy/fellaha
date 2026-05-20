// CommandeResponseDTO.java
package com.fellah.backend.dto.response;

import com.fellah.backend.model.enums.StatutCommande;
import lombok.Builder;
import lombok.Getter;
import lombok.Setter;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

@Getter @Setter @Builder
public class CommandeResponseDTO {
    private Long id;
    private String numero;
    private StatutCommande statut;
    private BigDecimal montantTotal;
    private String adresseLivraison;
    private String villeLivraison;
    private LocalDateTime dateCreation;
    private LocalDateTime dateAcceptation;
    private LocalDateTime dateLivraison;
    private String motifRefus;
    private Long clientId;
    private String nomClient;
    private String telephoneClient;
    private Long fellahId;
    private String nomFellah;
    private String telephoneFellah;
    private List<LigneCommandeResponseDTO> lignes;
}