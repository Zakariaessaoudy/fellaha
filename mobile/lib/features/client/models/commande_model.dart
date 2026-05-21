import '../../auth/models/utilisateur_model.dart';
import '../../farmer/screens/Product.dart';

class Commande {
  final int id;
  final String numero;
  final StatutCommande statut;
  final double montantTotal;
  final String adresseLivraison;
  final String villeLivraison;
  final DateTime dateCreation;
  final DateTime? dateAcceptation;
  final DateTime? dateLivraison;
  final String? motifRefus;
  final Utilisateur? client;
  final Utilisateur? fellah;
  final List<LigneCommande> lignes;

  Commande({
    required this.id,
    required this.numero,
    required this.statut,
    required this.montantTotal,
    required this.adresseLivraison,
    required this.villeLivraison,
    required this.dateCreation,
    this.dateAcceptation,
    this.dateLivraison,
    this.motifRefus,
    this.client,
    this.fellah,
    this.lignes = const [],
  });

  factory Commande.fromJson(Map<String, dynamic> json) {
    return Commande(
      id: json['id'] ?? 0,
      numero: json['numero'] ?? '',
      statut: StatutCommande.values.firstWhere(
            (e) => e.name == json['statut'],
        orElse: () => StatutCommande.EN_ATTENTE,
      ),
      // Correction des clés snake_case -> camelCase + protection null
      montantTotal: (json['montantTotal'] as num? ?? 0.0).toDouble(),
      adresseLivraison: json['adresseLivraison'] ?? '',
      villeLivraison: json['villeLivraison'] ?? '',

      dateCreation: json['dateCreation'] != null
          ? DateTime.parse(json['dateCreation'])
          : DateTime.now(),
      dateAcceptation: json['dateAcceptation'] != null
          ? DateTime.parse(json['dateAcceptation'])
          : null,
      dateLivraison: json['dateLivraison'] != null
          ? DateTime.parse(json['dateLivraison'])
          : null,

      motifRefus: json['motifRefus'],
      client: json['client'] != null ? Utilisateur.fromJson(json['client']) : null,
      fellah: json['fellah'] != null ? Utilisateur.fromJson(json['fellah']) : null,
      lignes: (json['lignes'] as List<dynamic>? ?? [])
          .map((l) => LigneCommande.fromJson(l))
          .toList(),
    );
  }
}

class LigneCommande {
  final int id;
  final int quantite;
  final double prixUnitaire;
  final double sousTotal;
  final Produit? produit;

  // ✅ 1. Étape clé : Ajouter ces variables pour intercepter les données plates du backend
  final String? nomProduit;
  final String? urlPhotoProduit;

  LigneCommande({
    required this.id,
    required this.quantite,
    required this.prixUnitaire,
    required this.sousTotal,
    this.produit,
    this.nomProduit,       // 👈
    this.urlPhotoProduit,  // 👈
  });

  factory LigneCommande.fromJson(Map<String, dynamic> json) {
    return LigneCommande(
      id: json['id'],
      quantite: json['quantite'],
      prixUnitaire: (json['prixUnitaire'] as num? ?? json['prix_unitaire'] as num? ?? 0).toDouble(),
      sousTotal: (json['sousTotal'] as num? ?? json['sous_total'] as num? ?? 0).toDouble(),

      // Si l'objet produit existe complet
      produit: json['produit'] != null ? Produit.fromJson(json['produit']) : null,

      // ✅ 2. Étape clé : Récupérer les clés alternatives du JSON envoyées par Spring Boot
      nomProduit: json['nomProduit'] ?? json['produitNom'] ?? json['nom_produit'],
      urlPhotoProduit: json['urlPhotoProduit'] ??
          json['photoProduit'] ??
          json['produitPhoto'] ??
          json['produit_photo'] ??
          json['imageUrl'],
    );
  }
}

enum Role { FELLAH, CLIENT, ADMIN }
enum StatutCommande { EN_ATTENTE, ACCEPTEE, REFUSEE, EXPEDIEE, LIVREE, ANNULEE }
enum StatutProduit { ACTIF, EPUISE, SUSPENDU }
enum Unite { KG, UNITE, LITRE, BOTTE, CAISSE }
enum TypeNotif { OTP, NOUVELLE_COMMANDE, COMMANDE_ACCEPTEE, COMMANDE_REFUSEE, COMMANDE_EXPEDIEE, COMMANDE_LIVREE, COMMANDE_ANNULEE }
enum StatutNotif { EN_ATTENTE, ENVOYE, ECHEC }