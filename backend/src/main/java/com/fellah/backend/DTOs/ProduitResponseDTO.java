package com.fellah.backend.DTOs;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import lombok.Builder;
import lombok.Getter;
import lombok.Setter;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

import com.fellah.backend.model.enums.StatutProduit;
import com.fellah.backend.model.enums.Unite;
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
    private String nomFellah;
    private String nomCategorie;
    private List<PhotoProduitResponseDTO> photos;
}