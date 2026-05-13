// lib/core/mock/mock_data.dart



import '../../auth/models/utilisateur_model.dart';
import '../../farmer/screens/Product.dart';
import 'cart_item_model.dart';
import 'commande_model.dart';

class MockData {
  // ─── CATEGORIES ──────────────────────────────────
  static final List<Categorie> categories = [
    Categorie(id: 1, nom: "Légumes",  icone: "🥦"),
    Categorie(id: 2, nom: "Fruits",   icone: "🍎"),
    Categorie(id: 3, nom: "Huiles",   icone: "🫒"),
    Categorie(id: 4, nom: "Miel",     icone: "🍯"),
    Categorie(id: 5, nom: "Céréales", icone: "🌾"),
  ];

  // ─── UTILISATEURS ────────────────────────────────
  static final Utilisateur clientTest = Utilisateur(
    id: 10,
    telephone: "+212600000001",
    email: "client@test.ma",
    nom: "Karim Benjelloun",
    role: Role.CLIENT,
    localisation: "Casablanca",
    photoUrl: "https://i.pravatar.cc/150?img=3",
    description: "Client régulier",
    actif: true,
    dateCreation: DateTime(2024, 1, 10),
  );

  static final List<Utilisateur> fellahs = [
    Utilisateur(
      id: 1,
      telephone: "+212612345678",
      email: "ahmed@fellah.ma",
      nom: "Ahmed El Fassi",
      role: Role.FELLAH,
      localisation: "Berrechid, Chaouia",
      photoUrl: "https://i.pravatar.cc/150?img=12",
      description: "Agriculteur bio depuis 10 ans, spécialisé en légumes.",
      actif: true,
      dateCreation: DateTime(2023, 1, 15),
    ),
    Utilisateur(
      id: 2,
      telephone: "+212698765432",
      email: "hassan@fellah.ma",
      nom: "Hassan Alami",
      role: Role.FELLAH,
      localisation: "Meknès",
      photoUrl: "https://i.pravatar.cc/150?img=7",
      description: "Producteur de fruits du Moyen Atlas.",
      actif: true,
      dateCreation: DateTime(2023, 3, 20),
    ),
    Utilisateur(
      id: 3,
      telephone: "+212655443322",
      email: "fatima@fellah.ma",
      nom: "Fatima Zahra",
      role: Role.FELLAH,
      localisation: "Safi",
      photoUrl: "https://i.pravatar.cc/150?img=47",
      description: "Productrice de légumes bio à Safi.",
      actif: true,
      dateCreation: DateTime(2023, 6, 5),
    ),
    Utilisateur(
      id: 4,
      telephone: "+212677889900",
      email: "youssef@fellah.ma",
      nom: "Youssef Bennani",
      role: Role.FELLAH,
      localisation: "Marrakech",
      photoUrl: "https://i.pravatar.cc/150?img=33",
      description: "Producteur d'huile d'olive depuis 15 ans.",
      actif: true,
      dateCreation: DateTime(2022, 11, 10),
    ),
  ];

  // ─── PRODUITS ─────────────────────────────────────
  static late final List<Produit> produits = [
    Produit(
      id: 1,
      nom: "Tomates rondes",
      description: "Tomates fraîches cultivées en plein champ à Berrechid. Sans pesticides, récoltées le matin même. Idéales pour salades et cuisine.",
      prix: 4.50,
      unite: Unite.KG,
      quantiteDisponible: 120,
      statut: StatutProduit.ACTIF,
      dateCreation: DateTime(2024, 5, 1),
      fellah: fellahs[0],
      categorie: categories[0],
      photos: [
        PhotoProduit(id: 1, url: "https://images.unsplash.com/photo-1592924357228-91a4daadcfea?w=800", ordre: 0),
        PhotoProduit(id: 2, url: "https://images.unsplash.com/photo-1546470427-e26264be0b0d?w=800", ordre: 1),
      ],
    ),
    Produit(
      id: 2,
      nom: "Pommes Golden",
      description: "Pommes dorées sucrées du Moyen Atlas, cueillies à la main. Riches en vitamines.",
      prix: 8.00,
      unite: Unite.KG,
      quantiteDisponible: 80,
      statut: StatutProduit.ACTIF,
      dateCreation: DateTime(2024, 4, 20),
      fellah: fellahs[1],
      categorie: categories[1],
      photos: [
        PhotoProduit(id: 3, url: "https://images.unsplash.com/photo-1567306226416-28f0efdc88ce?w=800", ordre: 0),
      ],
    ),
    Produit(
      id: 3,
      nom: "Carottes fraîches",
      description: "Carottes bio de Safi, riches en vitamines et en goût.",
      prix: 3.00,
      unite: Unite.KG,
      quantiteDisponible: 200,
      statut: StatutProduit.ACTIF,
      dateCreation: DateTime(2024, 5, 3),
      fellah: fellahs[2],
      categorie: categories[0],
      photos: [
        PhotoProduit(id: 4, url: "https://images.unsplash.com/photo-1598170845058-32b9d6a5da37?w=800", ordre: 0),
      ],
    ),
    Produit(
      id: 4,
      nom: "Huile d'olive extra",
      description: "Huile d'olive vierge extra pressée à froid, région de Marrakech. Goût fruité intense.",
      prix: 45.00,
      unite: Unite.LITRE,
      quantiteDisponible: 30,
      statut: StatutProduit.ACTIF,
      dateCreation: DateTime(2024, 3, 15),
      fellah: fellahs[3],
      categorie: categories[2],
      photos: [
        PhotoProduit(id: 5, url: "https://images.unsplash.com/photo-1474979266404-7eaacbcd87c5?w=800", ordre: 0),
      ],
    ),
    Produit(
      id: 5,
      nom: "Oignons rouges",
      description: "Oignons rouges de Haouz, doux et parfumés. Idéaux pour tajines.",
      prix: 2.50,
      unite: Unite.KG,
      quantiteDisponible: 300,
      statut: StatutProduit.ACTIF,
      dateCreation: DateTime(2024, 5, 5),
      fellah: fellahs[0],
      categorie: categories[0],
      photos: [
        PhotoProduit(id: 6, url: "https://images.unsplash.com/photo-1618512496248-a07fe83aa8cb?w=800", ordre: 0),
      ],
    ),
    Produit(
      id: 6,
      nom: "Miel de thym",
      description: "Miel naturel de thym récolté dans les montagnes du Rif. 100% pur et naturel.",
      prix: 120.00,
      unite: Unite.KG,
      quantiteDisponible: 0,
      statut: StatutProduit.EPUISE,
      dateCreation: DateTime(2024, 2, 10),
      fellah: fellahs[1],
      categorie: categories[3],
      photos: [
        PhotoProduit(id: 7, url: "https://images.unsplash.com/photo-1587049352846-4a222e784d38?w=800", ordre: 0),
      ],
    ),
  ];

  // ─── AVIS PRODUIT ─────────────────────────────────
  static final List<AvisProduit> avisProduits = [
    AvisProduit(
      id: 1,
      note: 5,
      commentaire: "Excellentes tomates, très fraîches !",
      dateCreation: DateTime(2024, 5, 10),
      client: clientTest,
    ),
    AvisProduit(
      id: 2,
      note: 4,
      commentaire: "Bonnes pommes, légèrement acides.",
      dateCreation: DateTime(2024, 4, 25),
      client: clientTest,
    ),
    AvisProduit(
      id: 3,
      note: 5,
      commentaire: "Huile exceptionnelle, je recommande !",
      dateCreation: DateTime(2024, 3, 20),
      client: clientTest,
    ),
  ];

  // ─── AVIS FELLAH ──────────────────────────────────
  static final List<AvisFellah> avisFellahs = [
    AvisFellah(
      id: 1,
      note: 5,
      commentaire: "Ahmed est très sérieux, livraison rapide.",
      dateCreation: DateTime(2024, 5, 12),
      client: clientTest,
      fellah: fellahs[0],
    ),
    AvisFellah(
      id: 2,
      note: 4,
      commentaire: "Produits de qualité, bon contact.",
      dateCreation: DateTime(2024, 4, 28),
      client: clientTest,
      fellah: fellahs[1],
    ),
  ];

  // ─── COMMANDES ────────────────────────────────────
  static late final List<Commande> commandes = [
    Commande(
      id: 1,
      numero: "CMD-20240501-0001",
      statut: StatutCommande.LIVREE,
      montantTotal: 49.50,
      adresseLivraison: "12 Rue Hassan II, Apt 3",
      villeLivraison: "Casablanca",
      dateCreation: DateTime(2024, 5, 1, 10, 30),
      dateAcceptation: DateTime(2024, 5, 1, 11, 0),
      dateLivraison: DateTime(2024, 5, 3, 14, 0),
      client: clientTest,
      fellah: fellahs[0],
      lignes: [
        LigneCommande(
          id: 1,
          quantite: 5,
          prixUnitaire: 4.50,
          sousTotal: 22.50,
          produit: produits[0],
        ),
        LigneCommande(
          id: 2,
          quantite: 9,
          prixUnitaire: 3.00,
          sousTotal: 27.00,
          produit: produits[2],
        ),
      ],
    ),
    Commande(
      id: 2,
      numero: "CMD-20240510-0002",
      statut: StatutCommande.ACCEPTEE,
      montantTotal: 90.00,
      adresseLivraison: "45 Boulevard Mohammed V",
      villeLivraison: "Casablanca",
      dateCreation: DateTime(2024, 5, 10, 9, 0),
      dateAcceptation: DateTime(2024, 5, 10, 9, 45),
      client: clientTest,
      fellah: fellahs[3],
      lignes: [
        LigneCommande(
          id: 3,
          quantite: 2,
          prixUnitaire: 45.00,
          sousTotal: 90.00,
          produit: produits[3],
        ),
      ],
    ),
    Commande(
      id: 3,
      numero: "CMD-20240515-0003",
      statut: StatutCommande.EN_ATTENTE,
      montantTotal: 40.00,
      adresseLivraison: "7 Rue des Orangers",
      villeLivraison: "Rabat",
      dateCreation: DateTime(2024, 5, 15, 16, 0),
      client: clientTest,
      fellah: fellahs[1],
      lignes: [
        LigneCommande(
          id: 4,
          quantite: 5,
          prixUnitaire: 8.00,
          sousTotal: 40.00,
          produit: produits[1],
        ),
      ],
    ),
    Commande(
      id: 4,
      numero: "CMD-20240503-0004",
      statut: StatutCommande.REFUSEE,
      montantTotal: 12.50,
      adresseLivraison: "23 Hay Riad",
      villeLivraison: "Rabat",
      dateCreation: DateTime(2024, 5, 3, 8, 0),
      motifRefus: "Stock insuffisant pour cette commande.",
      client: clientTest,
      fellah: fellahs[0],
      lignes: [
        LigneCommande(
          id: 5,
          quantite: 5,
          prixUnitaire: 2.50,
          sousTotal: 12.50,
          produit: produits[4],
        ),
      ],
    ),
  ];

  // ─── NOTIFICATIONS ────────────────────────────────
  static late final List<AppNotification> notifications = [
    AppNotification(
      id: 1,
      type: TypeNotif.COMMANDE_LIVREE,
      message: "Votre commande CMD-20240501-0001 a été livrée avec succès !",
      statut: StatutNotif.ENVOYE,
      dateEnvoi: DateTime(2024, 5, 3, 14, 5),
      commande: commandes[0],
    ),
    AppNotification(
      id: 2,
      type: TypeNotif.COMMANDE_ACCEPTEE,
      message: "Votre commande CMD-20240510-0002 a été acceptée par le fellah.",
      statut: StatutNotif.ENVOYE,
      dateEnvoi: DateTime(2024, 5, 10, 9, 46),
      commande: commandes[1],
    ),
    AppNotification(
      id: 3,
      type: TypeNotif.NOUVELLE_COMMANDE,
      message: "Nouvelle commande CMD-20240515-0003 reçue, en attente de confirmation.",
      statut: StatutNotif.ENVOYE,
      dateEnvoi: DateTime(2024, 5, 15, 16, 1),
      commande: commandes[2],
    ),
    AppNotification(
      id: 4,
      type: TypeNotif.COMMANDE_REFUSEE,
      message: "Votre commande CMD-20240503-0004 a été refusée. Motif : Stock insuffisant.",
      statut: StatutNotif.ENVOYE,
      dateEnvoi: DateTime(2024, 5, 3, 8, 30),
      commande: commandes[3],
    ),
  ];

  // ─── PANIER (CartItems) ───────────────────────────
  static final List<CartItem> panierTest = [
    CartItem(produit: produits[0], quantite: 3),
    CartItem(produit: produits[1], quantite: 2),
    CartItem(produit: produits[3], quantite: 1),
  ];
}