package com.fellah.backend.service.Impl;
@Service
@RequiredArgsConstructor
@Transactional
public class ProduitServiceImpl implements ProduitService {

    private final ProduitRepository produitRepo;
    private final CategorieRepository categorieRepo;
    private final UtilisateurRepository utilisateurRepo;
    private final ProduitMapper mapper;

    @Override
    public ProduitResponseDTO creer(ProduitRequestDTO dto,
                                    List<MultipartFile> photos,
                                    Long fellahId) throws IOException {
        // 1. Créer le produit
        Produit produit = mapper.toEntity(dto);
        produit.setFellah(fellah);
        produit.setCategorie(categorie);
        produitRepo.save(produit);

        // 2. Upload photos si présentes
        if (photos != null && !photos.isEmpty()) {
            for (int i = 0; i < photos.size(); i++) {
                Map result = cloudinaryService.upload(
                        photos.get(i),
                        "fellah/produits/" + produit.getId()
                );
                PhotoProduit photo = new PhotoProduit();
                photo.setUrl((String) result.get("secure_url"));
                photo.setPublicId((String) result.get("public_id"));
                photo.setPrincipale(i == 0); // première photo = principale
                produit.ajouterPhoto(photo);
            }
            produitRepo.save(produit);
        }

        return mapper.toDTO(produit);
    }

    @Override
    public ProduitResponseDTO modifier(Long id, ProduitRequestDTO dto, Long fellahId) {
        Produit produit = produitRepo.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Produit introuvable"));

        // Vérifier que le fellah est bien le propriétaire
        if (!produit.getFellah().getId().equals(fellahId))
            throw new AccessDeniedException("Accès refusé");

        Categorie categorie = categorieRepo.findById(dto.getCategorieId())
                .orElseThrow(() -> new ResourceNotFoundException("Catégorie introuvable"));

        mapper.updateEntity(dto, produit);
        produit.setCategorie(categorie);

        return mapper.toDTO(produitRepo.save(produit));
    }

    @Override
    public void supprimer(Long id, Long fellahId) {
        Produit produit = produitRepo.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Produit introuvable"));
        if (!produit.getFellah().getId().equals(fellahId))
            throw new AccessDeniedException("Accès refusé");
        produit.setStatut(StatutProduit.INACTIF); // soft delete
        produitRepo.save(produit);
    }

}