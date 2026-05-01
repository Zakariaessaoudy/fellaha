package com.fellah.backend.service;
@Service
@RequiredArgsConstructor
@Transactional
public class CategorieService {

    private final CategorieRepository categorieRepo;

    public CategorieResponseDTO creer(CategorieRequestDTO dto) {
        if (categorieRepo.existsByNom(dto.getNom()))
            throw new RuntimeException("Catégorie déjà existante");

        Categorie cat = new Categorie();
        cat.setNom(dto.getNom());
        cat.setIcone(dto.getIcone());
        return toDTO(categorieRepo.save(cat));
    }

    public List<CategorieResponseDTO> listerToutes() {
        return categorieRepo.findAll()
                .stream().map(this::toDTO).toList();
    }

    public CategorieResponseDTO getById(Long id) {
        return toDTO(categorieRepo.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Catégorie introuvable")));
    }

    public CategorieResponseDTO modifier(Long id, CategorieRequestDTO dto) {
        Categorie cat = categorieRepo.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Catégorie introuvable"));
        cat.setNom(dto.getNom());
        cat.setIcone(dto.getIcone());
        return toDTO(categorieRepo.save(cat));
    }

    public void supprimer(Long id) {
        categorieRepo.deleteById(id);
    }

    private CategorieResponseDTO toDTO(Categorie cat) {
        return CategorieResponseDTO.builder()
                .id(cat.getId())
                .nom(cat.getNom())
                .icone(cat.getIcone())
                .build();
    }
}