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
import com.fellah.backend.model.enums.Unite;




@Getter @Setter 
public class ProduitRequestDTO {
    @NotBlank @Size(min = 3, max = 100)
    private String nom;

    @Size(max = 500)
    private String description;

    @NotNull @DecimalMin("0.50")
    private BigDecimal prix;

    @NotNull
    private Unite unite;

    @NotNull @Min(0)
    private Integer quantiteDisponible;

    @NotNull
    private Long categorieId;
}