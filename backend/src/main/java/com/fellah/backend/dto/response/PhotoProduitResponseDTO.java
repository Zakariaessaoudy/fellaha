// PhotoProduitResponseDTO.java
package com.fellah.backend.dto.response;


import lombok.Builder;
import lombok.Getter;
import lombok.Setter;

@Getter @Setter @Builder
public class PhotoProduitResponseDTO {
    private Long id;
    private String url;
    private String publicId;
    private Integer ordre;
    private boolean principale;
}