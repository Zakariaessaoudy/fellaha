package ma.fst.gi;

import com.fellah.backend.repository.*;
import com.fellah.backend.dto.request.CommandeRequestDTO;
import com.fellah.backend.dto.response.CommandeResponseDTO;
import com.fellah.backend.model.*;
import com.fellah.backend.model.enums.StatutCommande;
import com.fellah.backend.service.CommandeService;
import com.fellah.backend.service.PanierService;
import com.fellah.backend.service.ProduitService;
import com.fellah.backend.service.UtilisateurService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class CommandeServiceTest {

    @Mock private CommandeRepository commandeRepository;
    @Mock private PanierService panierService;
    @Mock private UtilisateurService utilisateurService;
    @Mock private ProduitService produitService;
    @Mock private LignePanierRepository lignePanierRepository;
    @Mock private PhotoProduitRepository photoProduitRepository;

    @InjectMocks
    private CommandeService commandeService;

    private Utilisateur client;
    private Utilisateur fellah;
    private Produit produit;
    private Panier panier;
    private LignePanier lignePanier;

    @BeforeEach
    void setUp() {

        fellah = new Utilisateur();
        fellah.setId(1L);
        fellah.setNom("Fellah");

        client = new Utilisateur();
        client.setId(2L);
        client.setNom("Client");

        produit = new Produit();
        produit.setId(1L);
        produit.setNom("Tomates");
        produit.setPrix(new BigDecimal("5.00"));
        produit.setQuantiteDisponible(100);
        produit.setFellah(fellah);

        panier = new Panier();
        panier.setId(1L);
        panier.setClient(client);

        lignePanier = new LignePanier();
        lignePanier.setId(1L);
        lignePanier.setProduit(produit);
        lignePanier.setQuantite(2);
        lignePanier.setPrixUnitaire(new BigDecimal("5.00"));
        lignePanier.setPanier(panier);
    }

    // =========================
    // CREATION COMMANDE
    // =========================
    @Test
    void creerDepuisPanier_OK() {

        CommandeRequestDTO dto = new CommandeRequestDTO();
        dto.setAdresseLivraison("Casa");
        dto.setVilleLivraison("Casa");

        when(utilisateurService.findById(2L)).thenReturn(client);
        when(panierService.getOuCreerEntity(2L)).thenReturn(panier);
        when(lignePanierRepository.findByPanierId(1L)).thenReturn(List.of(lignePanier));

        when(commandeRepository.save(any())).thenAnswer(inv -> {
            Commande c = inv.getArgument(0);
            c.setId(1L);
            c.setClient(client);
            c.setFellah(fellah);
            return c;
        });

        CommandeResponseDTO result =
                commandeService.creerDepuisPanier(2L, dto);

        assertNotNull(result);
        assertEquals(StatutCommande.EN_ATTENTE, result.getStatut());
    }

    @Test
    void creerDepuisPanier_PanierVide_ThrowException() {

        when(utilisateurService.findById(2L)).thenReturn(client);
        when(panierService.getOuCreerEntity(2L)).thenReturn(panier);
        when(lignePanierRepository.findByPanierId(1L)).thenReturn(List.of());

        CommandeRequestDTO dto = new CommandeRequestDTO();
        dto.setAdresseLivraison("Casa");
        dto.setVilleLivraison("Casa");

        assertThrows(RuntimeException.class,
                () -> commandeService.creerDepuisPanier(2L, dto));
    }

    // =========================
    // ACCEPTER
    // =========================
    @Test
    void accepter_OK() {

        Commande commande = new Commande();
        commande.setId(1L);
        commande.setStatut(StatutCommande.EN_ATTENTE);
        commande.setClient(client);
        commande.setFellah(fellah);

        when(commandeRepository.findById(1L)).thenReturn(Optional.of(commande));
        when(commandeRepository.save(any())).thenReturn(commande);

        CommandeResponseDTO result =
                commandeService.accepter(1L, 1L);

        assertEquals(StatutCommande.ACCEPTEE, result.getStatut());
        assertNotNull(result.getDateAcceptation());
    }

    @Test
    void accepter_MauvaisStatut_ThrowException() {

        Commande commande = new Commande();
        commande.setId(1L);
        commande.setStatut(StatutCommande.ACCEPTEE);
        commande.setClient(client);
        commande.setFellah(fellah);

        when(commandeRepository.findById(1L)).thenReturn(Optional.of(commande));

        assertThrows(RuntimeException.class,
                () -> commandeService.accepter(1L, 1L));
    }

    // =========================
    // REFUSER
    // =========================
    @Test
    void refuser_OK() {

        Commande commande = new Commande();
        commande.setId(1L);
        commande.setStatut(StatutCommande.EN_ATTENTE);
        commande.setClient(client);
        commande.setFellah(fellah);

        when(commandeRepository.findById(1L)).thenReturn(Optional.of(commande));
        when(commandeRepository.save(any())).thenReturn(commande);

        CommandeResponseDTO result =
                commandeService.refuser(1L, 1L, "Stock épuisé");

        assertEquals(StatutCommande.REFUSEE, result.getStatut());
        assertEquals("Stock épuisé", result.getMotifRefus());
    }

    // =========================
    // ANNULER
    // =========================
    @Test
    void annuler_OK() {

        Commande commande = new Commande();
        commande.setId(1L);
        commande.setStatut(StatutCommande.EN_ATTENTE);
        commande.setClient(client);
        commande.setFellah(fellah);

        when(commandeRepository.findById(1L)).thenReturn(Optional.of(commande));
        when(commandeRepository.save(any())).thenReturn(commande);

        CommandeResponseDTO result =
                commandeService.annuler(1L, 2L);

        assertEquals(StatutCommande.ANNULEE, result.getStatut());
    }

    @Test
    void annuler_MauvaisClient_ThrowException() {

        Commande commande = new Commande();
        commande.setId(1L);
        commande.setStatut(StatutCommande.EN_ATTENTE);
        commande.setClient(client);

        when(commandeRepository.findById(1L)).thenReturn(Optional.of(commande));

        assertThrows(RuntimeException.class,
                () -> commandeService.annuler(1L, 99L));
    }
}