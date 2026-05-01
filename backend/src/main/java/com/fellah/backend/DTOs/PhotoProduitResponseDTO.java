package com.fellah.backend.DTOs;

import lombok.Builder;
import lombok.Getter;
import lombok.Setter;

@Getter @Setter @Builder
public class PhotoProduitResponseDTO {
    private Long id;
    private String url;
    private String publicId;   // pour suppression Cloudinary
    private boolean principale;
}