package com.fellah.backend.service;

import com.fellah.backend.model.Categorie;
import com.fellah.backend.model.Commande;
import com.fellah.backend.model.AvisProduit;
import com.fellah.backend.model.LigneCommande;
import com.fellah.backend.model.NotificationAdmin;
import com.fellah.backend.model.Produit;
import com.fellah.backend.model.Utilisateur;
import com.fellah.backend.model.enums.Role;
import com.fellah.backend.model.enums.StatutCommande;
import com.fellah.backend.model.enums.StatutProduit;
import com.fellah.backend.model.enums.TypeNotifAdmin;
import com.fellah.backend.model.enums.Unite;
import com.fellah.backend.repository.AvisProduitRepository;
import com.fellah.backend.repository.CategorieRepository;
import com.fellah.backend.repository.CommandeRepository;
import com.fellah.backend.repository.NotificationAdminRepository;
import com.fellah.backend.repository.ProduitRepository;
import com.fellah.backend.repository.UtilisateurRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class DemoDataService {

    public static final String DEMO_PASSWORD = "password123";

    private final UtilisateurRepository utilisateurRepository;
    private final CategorieRepository categorieRepository;
    private final ProduitRepository produitRepository;
    private final CommandeRepository commandeRepository;
    private final AvisProduitRepository avisProduitRepository;
    private final NotificationAdminRepository notificationAdminRepository;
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
        Utilisateur clientRabat = user(
                "client.rabat@fellaha.com",
                "+212666666665",
                "Nadia El Fassi",
                Role.CLIENT,
                "Restaurant bio et commandes régulières",
                "Rabat"
        );
        Utilisateur clientCasa = user(
                "client.casa@fellaha.com",
                "+212666666666",
                "Youssef Benali",
                Role.CLIENT,
                "Acheteur de produits frais pour famille",
                "Casablanca"
        );
        Utilisateur fellahAtlas = user(
                "fellah.atlas@fellaha.com",
                "+212666666667",
                "Coopérative Atlas",
                Role.FELLAH,
                "Coopérative de producteurs de pommes, miel et noix",
                "Azrou, Fès-Meknès"
        );
        Utilisateur fellahDoukkala = user(
                "fellah.doukkala@fellaha.com",
                "+212666666668",
                "Ferme Doukkala",
                Role.FELLAH,
                "Maraîchage raisonné et produits laitiers fermiers",
                "El Jadida, Casablanca-Settat"
        );

        Categorie legumes = category("Légumes", "🥕");
        Categorie fruits = category("Fruits", "🍊");
        Categorie aromatiques = category("Aromatiques", "🌿");
        Categorie huiles = category("Huiles", "🫒");
        Categorie miel = category("Miel", "🍯");
        Categorie cereales = category("Céréales", "🌾");
        Categorie produitsLaitiers = category("Produits laitiers", "🧀");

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
        Produit pommes = product(
                "Pommes de montagne",
                "Pommes croquantes cultivées dans les vergers d'Azrou.",
                new BigDecimal("16.00"),
                Unite.KG,
                180,
                StatutProduit.ACTIF,
                fellahAtlas,
                fruits
        );
        Produit mielAtlas = product(
                "Miel de thym",
                "Miel naturel de thym récolté en montagne.",
                new BigDecimal("95.00"),
                Unite.UNITE,
                45,
                StatutProduit.ACTIF,
                fellahAtlas,
                miel
        );
        Produit noix = product(
                "Noix décortiquées",
                "Noix de l'Atlas triées à la main.",
                new BigDecimal("70.00"),
                Unite.KG,
                60,
                StatutProduit.ACTIF,
                fellahAtlas,
                fruits
        );
        Produit pommesTerre = product(
                "Pommes de terre nouvelles",
                "Pommes de terre nouvelles de Doukkala.",
                new BigDecimal("7.50"),
                Unite.KG,
                450,
                StatutProduit.ACTIF,
                fellahDoukkala,
                legumes
        );
        Produit lait = product(
                "Lait fermier",
                "Lait frais pasteurisé, livraison le matin.",
                new BigDecimal("9.00"),
                Unite.LITRE,
                120,
                StatutProduit.ACTIF,
                fellahDoukkala,
                produitsLaitiers
        );
        Produit huileOlive = product(
                "Huile d'olive extra vierge",
                "Huile d'olive pressée à froid, bouteille 1L.",
                new BigDecimal("85.00"),
                Unite.LITRE,
                75,
                StatutProduit.ACTIF,
                fellah,
                huiles
        );
        Produit couscousBle = product(
                "Couscous de blé dur",
                "Couscous artisanal roulé à la main.",
                new BigDecimal("28.00"),
                Unite.KG,
                95,
                StatutProduit.ACTIF,
                fellahDoukkala,
                cereales
        );
        Produit coriandre = product(
                "Coriandre fraîche",
                "Bottes de coriandre fraîchement coupées.",
                new BigDecimal("3.50"),
                Unite.BOTTE,
                0,
                StatutProduit.EPUISE,
                fellah,
                aromatiques
        );

        List<Commande> orders = new ArrayList<>();
        orders.add(order(
                "CMD-DEMO-001",
                client,
                fellah,
                StatutCommande.EN_ATTENTE,
                "Quartier Talborjt, rue 12",
                "Agadir",
                tomates,
                2,
                LocalDateTime.now().minusHours(2)
        ));
        orders.add(order(
                "CMD-DEMO-002",
                client,
                fellah,
                StatutCommande.ACCEPTEE,
                "Avenue Hassan II",
                "Agadir",
                oranges,
                3,
                LocalDateTime.now().minusDays(1)
        ));
        orders.add(order("CMD-DEMO-003", clientRabat, fellahAtlas, StatutCommande.LIVREE,
                "Hay Riad, avenue Annakhil", "Rabat", mielAtlas, 1, LocalDateTime.now().minusDays(2)));
        orders.add(order("CMD-DEMO-004", clientCasa, fellahDoukkala, StatutCommande.EXPEDIEE,
                "Maarif, rue Socrate", "Casablanca", pommesTerre, 8, LocalDateTime.now().minusDays(3)));
        orders.add(order("CMD-DEMO-005", clientRabat, fellah, StatutCommande.ANNULEE,
                "Agdal, rue Oued Sebou", "Rabat", huileOlive, 1, LocalDateTime.now().minusDays(4)));
        orders.add(order("CMD-DEMO-006", clientCasa, fellahAtlas, StatutCommande.ACCEPTEE,
                "Ain Diab, boulevard de l'Océan", "Casablanca", pommes, 5, LocalDateTime.now().minusDays(5)));
        orders.add(order("CMD-DEMO-007", client, fellahDoukkala, StatutCommande.LIVREE,
                "Quartier Dakhla", "Agadir", lait, 6, LocalDateTime.now().minusDays(7)));
        orders.add(order("CMD-DEMO-008", clientRabat, fellahDoukkala, StatutCommande.REFUSEE,
                "Souissi, rue des Zaers", "Rabat", couscousBle, 2, LocalDateTime.now().minusDays(9)));
        orders.add(order("CMD-DEMO-009", clientCasa, fellah, StatutCommande.LIVREE,
                "Sidi Maarouf", "Casablanca", menthe, 8, LocalDateTime.now().minusDays(11)));
        orders.add(order("CMD-DEMO-010", client, fellahAtlas, StatutCommande.EN_ATTENTE,
                "Cité Suisse", "Agadir", noix, 1, LocalDateTime.now().minusDays(15)));
        orders.add(order("CMD-DEMO-011", clientRabat, fellah, StatutCommande.LIVREE,
                "Avenue Mohammed V", "Rabat", tomates, 4, LocalDateTime.now().minusDays(20)));
        orders.add(order("CMD-DEMO-012", clientCasa, fellahDoukkala, StatutCommande.ACCEPTEE,
                "Bourgogne", "Casablanca", pommesTerre, 12, LocalDateTime.now().minusDays(27)));

        review(client, tomates, 5, "Très fraîches, parfaites pour la salade.");
        review(clientRabat, mielAtlas, 5, "Excellent miel, goût authentique.");
        review(clientCasa, pommesTerre, 4, "Bon calibre et livraison rapide.");
        review(client, lait, 4, "Produit frais, emballage correct.");
        review(clientRabat, huileOlive, 5, "Très bonne huile d'olive.");
        review(clientCasa, pommes, 4, "Pommes croquantes et bien conservées.");

        notifyAdmin(TypeNotifAdmin.ORDER, "Nouvelle commande client",
                "CMD-DEMO-001 attend la validation du fellah.", orders.get(0).getId(), false);
        notifyAdmin(TypeNotifAdmin.ORDER, "Commande expédiée",
                "CMD-DEMO-004 est en cours de livraison vers Casablanca.", orders.get(3).getId(), false);
        notifyAdmin(TypeNotifAdmin.ORDER, "Commande livrée",
                "CMD-DEMO-003 a été livrée avec succès.", orders.get(2).getId(), true);
        notifyAdmin(TypeNotifAdmin.REPORT, "Stock à surveiller",
                "Coriandre fraîche est épuisée et doit être réapprovisionnée.", coriandre.getId(), false);

        Map<String, Object> result = new LinkedHashMap<>();
        result.put("password", DEMO_PASSWORD);
        result.put("accounts", Map.of(
                "admin", admin1.getEmail(),
                "admin2", admin2.getEmail(),
                "client", client.getEmail(),
                "clientRabat", clientRabat.getEmail(),
                "clientCasa", clientCasa.getEmail(),
                "fellah", fellah.getEmail(),
                "fellahAtlas", fellahAtlas.getEmail(),
                "fellahDoukkala", fellahDoukkala.getEmail()
        ));
        result.put("categories", Map.of(
                "legumes", legumes.getId(),
                "fruits", fruits.getId(),
                "aromatiques", aromatiques.getId(),
                "huiles", huiles.getId(),
                "miel", miel.getId(),
                "cereales", cereales.getId(),
                "produitsLaitiers", produitsLaitiers.getId()
        ));
        Map<String, Long> products = new LinkedHashMap<>();
        products.put("tomates", tomates.getId());
        products.put("oranges", oranges.getId());
        products.put("menthe", menthe.getId());
        products.put("pommes", pommes.getId());
        products.put("mielAtlas", mielAtlas.getId());
        products.put("noix", noix.getId());
        products.put("pommesTerre", pommesTerre.getId());
        products.put("lait", lait.getId());
        products.put("huileOlive", huileOlive.getId());
        products.put("couscousBle", couscousBle.getId());
        products.put("coriandre", coriandre.getId());
        result.put("products", products);
        result.put("orders", orders.stream().map(Commande::getNumero).toList());
        result.put("dashboard", Map.of(
                "activeProducts", produitRepository.countByStatut(StatutProduit.ACTIF),
                "orders", commandeRepository.count(),
                "reviews", avisProduitRepository.count(),
                "unreadNotifications", notificationAdminRepository.countByLuFalse()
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
        Utilisateur user = utilisateurRepository.findByEmail(email).orElseGet(Utilisateur::new);
        user.setEmail(email);
        user.setTelephone(telephone);
        user.setNom(nom);
        if (user.getMotDePasseHash() == null || user.getMotDePasseHash().isBlank()) {
            user.setMotDePasseHash(passwordEncoder.encode(DEMO_PASSWORD));
        }
        user.setRole(role);
        user.setDescription(description);
        user.setLocalisation(localisation);
        user.setActif(true);
        if (user.getDateCreation() == null) {
            user.setDateCreation(LocalDateTime.now().minusDays(role == Role.ADMIN ? 35 : 10));
        }
        return utilisateurRepository.save(user);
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
        Produit product = produitRepository.searchAdmin(nom, org.springframework.data.domain.PageRequest.of(0, 1))
                .stream()
                .filter(existingProduct -> existingProduct.getNom().equalsIgnoreCase(nom))
                .findFirst()
                .orElseGet(Produit::new);
        product.setNom(nom);
        product.setDescription(description);
        product.setPrix(prix);
        product.setUnite(unite);
        product.setQuantiteDisponible(quantity);
        product.setStatut(status);
        product.setFellah(fellah);
        product.setCategorie(category);
        if (product.getDateCreation() == null) {
            product.setDateCreation(LocalDateTime.now().minusDays(6));
        }
        return produitRepository.save(product);
    }

    private Commande order(
            String numero,
            Utilisateur client,
            Utilisateur fellah,
            StatutCommande status,
            String address,
            String city,
            Produit product,
            int quantity,
            LocalDateTime createdAt
    ) {
        Commande order = commandeRepository.findByNumero(numero).orElseGet(Commande::new);
        BigDecimal qty = BigDecimal.valueOf(quantity);
        BigDecimal subtotal = product.getPrix().multiply(qty);

        order.setNumero(numero);
        order.setClient(client);
        order.setFellah(fellah);
        order.setStatut(status);
        order.setAdresseLivraison(address);
        order.setVilleLivraison(city);
        order.setMontantTotal(subtotal);
        if (order.getDateCreation() == null) {
            order.setDateCreation(createdAt);
        }
        if (status == StatutCommande.ACCEPTEE || status == StatutCommande.EXPEDIEE || status == StatutCommande.LIVREE) {
            order.setDateAcceptation(createdAt.plusHours(4));
        }
        if (status == StatutCommande.LIVREE) {
            order.setDateLivraison(createdAt.plusDays(1));
        }
        if (status == StatutCommande.REFUSEE) {
            order.setMotifRefus("Stock insuffisant pour cette commande demo");
        }
        if (order.getLignes().isEmpty()) {
            LigneCommande line = new LigneCommande();
            line.setProduit(product);
            line.setQuantite(quantity);
            line.setPrixUnitaire(product.getPrix());
            line.setSousTotal(subtotal);
            order.ajouterLigne(line);
        }

        return commandeRepository.save(order);
    }

    private void review(Utilisateur client, Produit product, int note, String comment) {
        boolean exists = avisProduitRepository.findAll().stream()
                .anyMatch(review -> review.getClient().getId().equals(client.getId())
                        && review.getProduit().getId().equals(product.getId()));
        if (exists) return;

        AvisProduit review = new AvisProduit();
        review.setClient(client);
        review.setProduit(product);
        review.setNote(note);
        review.setCommentaire(comment);
        review.setDateCreation(LocalDateTime.now().minusDays(3));
        avisProduitRepository.save(review);
    }

    private void notifyAdmin(TypeNotifAdmin type, String title, String message, Long refId, boolean read) {
        boolean exists = notificationAdminRepository.findAll().stream()
                .anyMatch(notification -> notification.getType() == type
                        && notification.getTitre().equals(title)
                        && notification.getMessage().equals(message));
        if (exists) return;

        NotificationAdmin notification = new NotificationAdmin();
        notification.setType(type);
        notification.setTitre(title);
        notification.setMessage(message);
        notification.setRefId(refId);
        notification.setLu(read);
        notification.setDateCreation(LocalDateTime.now().minusHours(read ? 18 : 2));
        notificationAdminRepository.save(notification);
    }
}
