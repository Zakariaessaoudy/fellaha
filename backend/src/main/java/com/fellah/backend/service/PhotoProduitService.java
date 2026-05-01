package com.fellah.backend.service;
@Service
@RequiredArgsConstructor
@Transactional
public class PhotoProduitService {

    private final PhotoProduitRepository photoRepo;
    private final ProduitRepository produitRepo;
    private final CloudinaryService cloudinaryService;

    public PhotoProduitResponseDTO ajouterPhoto(Long produitId, MultipartFile file, boolean principale) throws IOException {
        Produit produit = produitRepo.findById(produitId)
                .orElseThrow(() -> new ResourceNotFoundException("Produit introuvable"));

        // Upload vers Cloudinary
        Map result = cloudinaryService.upload(file, "fellah/produits/" + produitId);

        PhotoProduit photo = new PhotoProduit();
        photo.setUrl((String) result.get("secure_url"));
        photo.setPublicId((String) result.get("public_id"));
        photo.setPrincipale(principale);
        produit.ajouterPhoto(photo);  // méthode helper du modèle

        photoRepo.save(photo);
        return toDTO(photo);
    }

    public void supprimerPhoto(Long photoId) throws IOException {
        PhotoProduit photo = photoRepo.findById(photoId)
                .orElseThrow(() -> new ResourceNotFoundException("Photo introuvable"));

        cloudinaryService.delete(photo.getPublicId()); // supprime de Cloudinary
        photoRepo.delete(photo);
    }
}