package ma.fst.gi;

import com.fellah.backend.repository.PhotoProduitRepository;
import com.fellah.backend.repository.ProduitRepository;
import com.fellah.backend.dto.request.ProduitRequestDTO;
import com.fellah.backend.dto.response.ProduitResponseDTO;
import com.fellah.backend.exception.ResourceNotFoundException;
import com.fellah.backend.model.*;
import com.fellah.backend.model.enums.StatutProduit;
import com.fellah.backend.model.enums.Unite;
import com.fellah.backend.service.CategorieService;
import com.fellah.backend.service.CloudinaryService;
import com.fellah.backend.service.ProduitService;
import com.fellah.backend.service.UtilisateurService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.data.domain.*;

import java.math.BigDecimal;
import java.util.*;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class ProduitService1Test {

    @Mock private ProduitRepository produitRepository;
    @Mock private PhotoProduitRepository photoProduitRepository;
    @Mock private UtilisateurService utilisateurService;
    @Mock private CategorieService categorieService;
    @Mock private CloudinaryService cloudinaryService;

    @InjectMocks
    private ProduitService produitService;

    private Utilisateur fellah;
    private Categorie categorie;
    private Produit produit;

    @BeforeEach
    void setUp() {
        fellah = new Utilisateur();
        fellah.setId(1L);
        fellah.setNom("Test Fellah");

        categorie = new Categorie();
        categorie.setId(1L);
        categorie.setNom("Légumes");

        produit = new Produit();
        produit.setId(1L);
        produit.setNom("Tomates");
        produit.setDescription("Fraîches");
        produit.setPrix(new BigDecimal("5.00"));
        produit.setUnite(Unite.KG);
        produit.setQuantiteDisponible(100);
        produit.setStatut(StatutProduit.ACTIF);
        produit.setFellah(fellah);
        produit.setCategorie(categorie);
        produit.setPhotos(new ArrayList<>());
    }

    @Test
    void getById_OK() {
        when(produitRepository.findById(1L)).thenReturn(Optional.of(produit));
        when(photoProduitRepository.findByProduitId(1L)).thenReturn(List.of());

        ProduitResponseDTO result = produitService.getById(1L);

        assertNotNull(result);
        assertEquals("Tomates", result.getNom());
        assertEquals(new BigDecimal("5.00"), result.getPrix());
    }

    @Test
    void getById_NotFound() {
        when(produitRepository.findById(99L)).thenReturn(Optional.empty());

        assertThrows(ResourceNotFoundException.class,
                () -> produitService.getById(99L));
    }

    @Test
    void listerActifs_OK() {
        Page<Produit> page = new PageImpl<>(List.of(produit));

        when(produitRepository.findByStatut(eq(StatutProduit.ACTIF), any(Pageable.class)))
                .thenReturn(page);
        when(photoProduitRepository.findByProduitId(1L)).thenReturn(List.of());

        Page<ProduitResponseDTO> result = produitService.listerActifs(Pageable.unpaged());

        assertEquals(1, result.getTotalElements());
    }

    @Test
    void modifier_NonAutorise() {
        ProduitRequestDTO dto = new ProduitRequestDTO();
        dto.setCategorieId(1L);

        when(produitRepository.findById(1L)).thenReturn(Optional.of(produit));

        assertThrows(RuntimeException.class,
                () -> produitService.modifier(1L, dto, 99L));
    }

    @Test
    void supprimer_OK() {
        when(produitRepository.findById(1L)).thenReturn(Optional.of(produit));

        produitService.supprimer(1L, 1L);

        verify(produitRepository).delete(produit);
    }

    @Test
    void supprimer_NonAutorise() {
        when(produitRepository.findById(1L)).thenReturn(Optional.of(produit));

        assertThrows(RuntimeException.class,
                () -> produitService.supprimer(1L, 99L));
    }

    @Test
    void changerStatut_OK() {
        when(produitRepository.findById(1L)).thenReturn(Optional.of(produit));
        when(produitRepository.save(any())).thenReturn(produit);
        when(photoProduitRepository.findByProduitId(1L)).thenReturn(List.of());

        ProduitResponseDTO result =
                produitService.changerStatut(1L, "SUSPENDU", 1L);

        assertEquals(StatutProduit.SUSPENDU, result.getStatut());
    }
}