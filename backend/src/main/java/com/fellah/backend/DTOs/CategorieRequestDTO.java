package com.fellah.backend.DTOs;
@Getter @Setter
public class CategorieRequestDTO {
    @NotBlank @Size(max = 50)
    private String nom;

    @Size(max = 100)
    private String icone;
}
