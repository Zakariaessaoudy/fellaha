package com.fellah.backend.dto.request;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class CommandeRequestDTO {
    private String adresseLivraison;
    private String villeLivraison;

}