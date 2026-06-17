import '../../auth/models/utilisateur_model.dart';
import '../../farmer/screens/Product.dart';
import '../../../core/utils/json_utils.dart';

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
      id: parseInt(json['id']),
      numero: json['numero']?.toString() ?? json['id']?.toString() ?? '',
      statut: _parseCommandeStatus(json['statut'] ?? json['status']),
      // Correction des clés snake_case -> camelCase + protection null
      montantTotal: parseDouble(
        json['montantTotal'] ?? json['total'] ?? json['amount'],
      ),
      adresseLivraison: json['adresseLivraison'] ?? '',
      villeLivraison: json['villeLivraison'] ?? '',

      dateCreation: parseDate(json['dateCreation'] ?? json['createdAt']),
      dateAcceptation: json['dateAcceptation'] != null
          ? parseDate(json['dateAcceptation'])
          : null,
      dateLivraison: json['dateLivraison'] != null
          ? parseDate(json['dateLivraison'])
          : null,

      motifRefus: json['motifRefus'],
      client: json['client'] != null
          ? Utilisateur.fromJson(json['client'])
          : json['clientId'] != null
          ? Utilisateur(
              id: parseInt(json['clientId']),
              nom: json['nomClient'] ?? 'Client',
              telephone: json['telephoneClient'] ?? '',
              role: Role.CLIENT,
              actif: true,
              dateCreation: DateTime.now(),
            )
          : null,
      fellah: json['fellah'] != null
          ? Utilisateur.fromJson(json['fellah'])
          : json['fellahId'] != null
          ? Utilisateur(
              id: parseInt(json['fellahId']),
              nom: json['nomFellah'] ?? 'Fellah',
              telephone: json['telephoneFellah'] ?? '',
              role: Role.FELLAH,
              actif: true,
              dateCreation: DateTime.now(),
            )
          : null,
      lignes: ((json['lignes'] ?? json['items']) as List<dynamic>? ?? [])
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
    this.nomProduit, // 👈
    this.urlPhotoProduit, // 👈
  });

  factory LigneCommande.fromJson(Map<String, dynamic> json) {
    return LigneCommande(
      id: parseInt(json['id']),
      quantite: parseInt(json['quantite']),
      prixUnitaire: parseDouble(json['prixUnitaire'] ?? json['prix_unitaire']),
      sousTotal: parseDouble(json['sousTotal'] ?? json['sous_total']),

      // Si l'objet produit existe complet
      produit: json['produit'] != null
          ? Produit.fromJson(json['produit'])
          : null,

      // ✅ 2. Étape clé : Récupérer les clés alternatives du JSON envoyées par Spring Boot
      nomProduit:
          json['nomProduit'] ??
          json['produitNom'] ??
          json['nom_produit'] ??
          json['productName'],
      urlPhotoProduit:
          json['urlPhotoProduit'] ??
          json['photoPrincipale'] ??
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

enum TypeNotif {
  OTP,
  NOUVELLE_COMMANDE,
  COMMANDE_ACCEPTEE,
  COMMANDE_REFUSEE,
  COMMANDE_EXPEDIEE,
  COMMANDE_LIVREE,
  COMMANDE_ANNULEE,
}

enum StatutNotif { EN_ATTENTE, ENVOYE, ECHEC }

StatutCommande _parseCommandeStatus(dynamic value) {
  switch ('${value ?? 'EN_ATTENTE'}'.toUpperCase()) {
    case 'ACCEPTEE':
    case 'ACCEPTÉE':
    case 'CONFIRMED':
    case 'ACCEPTED':
      return StatutCommande.ACCEPTEE;
    case 'REFUSEE':
    case 'REFUSÉE':
      return StatutCommande.REFUSEE;
    case 'EXPEDIEE':
    case 'EXPÉDIÉE':
    case 'SHIPPED':
      return StatutCommande.EXPEDIEE;
    case 'LIVREE':
    case 'LIVRÉE':
    case 'DELIVERED':
      return StatutCommande.LIVREE;
    case 'ANNULEE':
    case 'ANNULÉE':
    case 'CANCELLED':
    case 'CANCELED':
      return StatutCommande.ANNULEE;
    default:
      return StatutCommande.EN_ATTENTE;
  }
}
