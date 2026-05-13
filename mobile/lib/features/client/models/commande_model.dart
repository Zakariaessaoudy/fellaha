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
      id: json['id'],
      numero: json['numero'],
      statut: StatutCommande.values.firstWhere((e) => e.name == json['statut']),
      montantTotal: (json['montant_total'] as num).toDouble(),
      adresseLivraison: json['adresse_livraison'],
      villeLivraison: json['ville_livraison'],
      dateCreation: DateTime.parse(json['date_creation']),
      dateAcceptation: json['date_acceptation'] != null
          ? DateTime.parse(json['date_acceptation'])
          : null,
      dateLivraison: json['date_livraison'] != null
          ? DateTime.parse(json['date_livraison'])
          : null,
      motifRefus: json['motif_refus'],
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

  LigneCommande({
    required this.id,
    required this.quantite,
    required this.prixUnitaire,
    required this.sousTotal,
    this.produit,
  });

  factory LigneCommande.fromJson(Map<String, dynamic> json) {
    return LigneCommande(
      id: json['id'],
      quantite: json['quantite'],
      prixUnitaire: (json['prix_unitaire'] as num).toDouble(),
      sousTotal: (json['sous_total'] as num).toDouble(),
      produit: json['produit'] != null ? Produit.fromJson(json['produit']) : null,
    );
  }
}
enum Role { FELLAH, CLIENT, ADMIN }
enum StatutCommande { EN_ATTENTE, ACCEPTEE, REFUSEE, EXPEDIEE, LIVREE, ANNULEE }
enum StatutProduit { ACTIF, EPUISE, SUSPENDU }
enum Unite { KG, UNITE, LITRE, BOTTE, CAISSE }
enum TypeNotif { OTP, NOUVELLE_COMMANDE, COMMANDE_ACCEPTEE, COMMANDE_REFUSEE, COMMANDE_EXPEDIEE, COMMANDE_LIVREE, COMMANDE_ANNULEE }
enum StatutNotif { EN_ATTENTE, ENVOYE, ECHEC }