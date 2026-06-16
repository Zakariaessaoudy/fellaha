package com.fellah.backend.service;

import com.fellah.backend.model.Categorie;
import com.fellah.backend.model.Commande;
import com.fellah.backend.model.LigneCommande;
import com.fellah.backend.model.Produit;
import com.fellah.backend.model.Utilisateur;
import com.fellah.backend.model.enums.Role;
import com.fellah.backend.model.enums.StatutCommande;
import com.fellah.backend.model.enums.StatutProduit;
import com.fellah.backend.model.enums.Unite;
import com.fellah.backend.repository.CategorieRepository;
import com.fellah.backend.repository.CommandeRepository;
import com.fellah.backend.repository.ProduitRepository;
import com.fellah.backend.repository.UtilisateurRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.LinkedHashMap;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class DemoDataService {

    public static final String DEMO_PASSWORD = "password123";

    private final UtilisateurRepository utilisateurRepository;
    private final CategorieRepository categorieRepository;
    private final ProduitRepository produitRepository;
    private final CommandeRepository commandeRepository;
    private final PasswordEncoder passwordEncoder;

    @Transactional
    public Map<String, Object> seed() {
        Utilisateur admin1 = user(
                "admin1@fellaha.com",
                "+212666666661",
                "Admin Principal",
                Role.ADMIN,
                "Administration FELLah",
                "Casablanca"
        );
        Utilisateur admin2 = user(
                "admin2@fellaha.com",
                "+212666666662",
                "Admin Support",
                Role.ADMIN,
                "Support dashboard",
                "Rabat"
        );
        Utilisateur client = user(
                "client@fellaha.com",
                "+212666666663",
                "Client Demo",
                Role.CLIENT,
                "Acheteur demo",
                "Agadir"
        );
        Utilisateur fellah = user(
                "fellah@fellaha.com",
                "+212666666664",
                "Fellah Demo",
                Role.FELLAH,
                "Producteur local demo",
                "Souss-Massa, Agadir"
        );

        Categorie legumes = category("Légumes", "🥕");
        Categorie fruits = category("Fruits", "🍊");
        Categorie aromatiques = category("Aromatiques", "🌿");

        Produit tomates = product(
                "Tomates cerises",
                "Tomates cerises fraîches produites à Agadir.",
                new BigDecimal("18.00"),
                Unite.KG,
                120,
                StatutProduit.ACTIF,
                fellah,
                legumes
        );
        Produit oranges = product(
                "Oranges locales",
                "Oranges de saison, douces et juteuses.",
                new BigDecimal("12.00"),
                Unite.KG,
                200,
                StatutProduit.ACTIF,
                fellah,
                fruits
        );
        Produit menthe = product(
                "Menthe fraîche",
                "Bottes de menthe fraîche pour thé et cuisine.",
                new BigDecimal("4.00"),
                Unite.BOTTE,
                80,
                StatutProduit.ACTIF,
                fellah,
                aromatiques
        );

        Commande pending = order(
                "CMD-DEMO-001",
                client,
                fellah,
                StatutCommande.EN_ATTENTE,
                "Quartier Talborjt, rue 12",
                "Agadir",
                tomates,
                2
        );
        Commande accepted = order(
                "CMD-DEMO-002",
                client,
                fellah,
                StatutCommande.ACCEPTEE,
                "Avenue Hassan II",
                "Agadir",
                oranges,
                3
        );

        Map<String, Object> result = new LinkedHashMap<>();
        result.put("password", DEMO_PASSWORD);
        result.put("accounts", Map.of(
                "admin", admin1.getEmail(),
                "admin2", admin2.getEmail(),
                "client", client.getEmail(),
                "fellah", fellah.getEmail()
        ));
        result.put("categories", Map.of(
                "legumes", legumes.getId(),
                "fruits", fruits.getId(),
                "aromatiques", aromatiques.getId()
        ));
        result.put("products", Map.of(
                "tomates", tomates.getId(),
                "oranges", oranges.getId(),
                "menthe", menthe.getId()
        ));
        result.put("orders", Map.of(
                "pending", pending.getNumero(),
                "accepted", accepted.getNumero()
        ));
        return result;
    }

    private Utilisateur user(
            String email,
            String telephone,
            String nom,
            Role role,
            String description,
            String localisation
    ) {
        return utilisateurRepository.findByEmail(email).orElseGet(() -> {
            Utilisateur user = new Utilisateur();
            user.setEmail(email);
            user.setTelephone(telephone);
            user.setNom(nom);
            user.setMotDePasseHash(passwordEncoder.encode(DEMO_PASSWORD));
            user.setRole(role);
            user.setDescription(description);
            user.setLocalisation(localisation);
            user.setActif(true);
            return utilisateurRepository.save(user);
        });
    }

    private Categorie category(String nom, String icone) {
        return categorieRepository.findAll().stream()
                .filter(category -> category.getNom().equalsIgnoreCase(nom))
                .findFirst()
                .orElseGet(() -> {
                    Categorie category = new Categorie();
                    category.setNom(nom);
                    category.setIcone(icone);
                    return categorieRepository.save(category);
                });
    }

    private Produit product(
            String nom,
            String description,
            BigDecimal prix,
            Unite unite,
            Integer quantity,
            StatutProduit status,
            Utilisateur fellah,
            Categorie category
    ) {
        return produitRepository.searchAdmin(nom, org.springframework.data.domain.PageRequest.of(0, 1))
                .stream()
                .filter(product -> product.getNom().equalsIgnoreCase(nom))
                .findFirst()
                .orElseGet(() -> {
                    Produit product = new Produit();
                    product.setNom(nom);
                    product.setDescription(description);
                    product.setPrix(prix);
                    product.setUnite(unite);
                    product.setQuantiteDisponible(quantity);
                    product.setStatut(status);
                    product.setFellah(fellah);
                    product.setCategorie(category);
                    return produitRepository.save(product);
                });
    }

    private Commande order(
            String numero,
            Utilisateur client,
            Utilisateur fellah,
            StatutCommande status,
            String address,
            String city,
            Produit product,
            int quantity
    ) {
        return commandeRepository.findByNumero(numero).orElseGet(() -> {
            BigDecimal qty = BigDecimal.valueOf(quantity);
            BigDecimal subtotal = product.getPrix().multiply(qty);

            Commande order = new Commande();
            order.setNumero(numero);
            order.setClient(client);
            order.setFellah(fellah);
            order.setStatut(status);
            order.setAdresseLivraison(address);
            order.setVilleLivraison(city);
            order.setMontantTotal(subtotal);
            if (status == StatutCommande.ACCEPTEE) {
                order.setDateAcceptation(LocalDateTime.now());
            }

            LigneCommande line = new LigneCommande();
            line.setProduit(product);
            line.setQuantite(quantity);
            line.setPrixUnitaire(product.getPrix());
            line.setSousTotal(subtotal);
            order.ajouterLigne(line);

            return commandeRepository.save(order);
        });
    }
}
