package com.fellah.backend.service;

import com.fellah.backend.dto.response.PhotoProduitResponseDTO;

import com.fellah.backend.Repository.PhotoProduitRepository;
import com.fellah.backend.Repository.ProduitRepository;
import com.fellah.backend.exception.ResourceNotFoundException;
import com.fellah.backend.model.PhotoProduit;
import com.fellah.backend.model.Produit;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.List;
import java.util.Map;

@Slf4j
@Service
@RequiredArgsConstructor
@Transactional
public class PhotoProduitService {

    private final PhotoProduitRepository photoRepository;
    private final ProduitRepository produitRepository;
    private final CloudinaryService cloudinaryService;

public PhotoProduitResponseDTO ajouterPhoto(Long produitId, MultipartFile file, boolean principale) throws IOException {
    Produit produit = produitRepository.findById(produitId)
            .orElseThrow(() -> new ResourceNotFoundException("Produit introuvable : " + produitId));

    List<PhotoProduit> existantes = photoRepository.findByProduitId(produitId);
    if (existantes.size() >= 4) {
        throw new RuntimeException("Maximum 4 photos par produit");
    }

    Map result = cloudinaryService.upload(file, "fellah/produits");
    String url = (String) result.get("secure_url");
    String publicId = (String) result.get("public_id"); 

    PhotoProduit photo = new PhotoProduit();
    photo.setUrl(url);
    photo.setPublicId(publicId);                       
    photo.setOrdre(principale ? 0 : existantes.size());
    photo.setProduit(produit);

    PhotoProduit saved = photoRepository.save(photo);

    return PhotoProduitResponseDTO.builder()
            .id(saved.getId())
            .url(saved.getUrl())
            .publicId(saved.getPublicId())               
            .ordre(saved.getOrdre())
            .principale(principale)
            .build();
}

public void supprimerPhoto(Long photoId) throws IOException {
    PhotoProduit photo = photoRepository.findById(photoId)
            .orElseThrow(() -> new ResourceNotFoundException("Photo introuvable : " + photoId));

    cloudinaryService.delete(photo.getPublicId());    
    photoRepository.delete(photo);
}


}