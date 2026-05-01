package com.fellah.backend.DTOs;

import lombok.Builder;
import lombok.Getter;
import lombok.Setter;

@Getter @Setter @Builder
public class CategorieResponseDTO {
    private Long id;
    private String nom;
    private String icone;
}