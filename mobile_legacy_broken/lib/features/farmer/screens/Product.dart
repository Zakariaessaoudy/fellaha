/*import '../../auth/models/utilisateur_model.dart';
import '../../client/models/commande_model.dart';

class Produit {
  final int id;
  final String nom;
  final String? description;
  final double prix;
  final Unite unite;
  final int quantiteDisponible;
  final StatutProduit statut;
  final DateTime dateCreation;
  final Utilisateur? fellah;
  final Categorie? categorie;
  final List<PhotoProduit> photos;

  Produit({
    required this.id,
    required this.nom,
    this.description,
    required this.prix,
    required this.unite,
    required this.quantiteDisponible,
    required this.statut,
    required this.dateCreation,
    this.fellah,
    this.categorie,
    this.photos = const [],
  });

  factory Produit.fromJson(Map<String, dynamic> json) {
    return Produit(
      id: json['id'],
      nom: json['nom'],
      description: json['description'],
      prix: (json['prix'] as num).toDouble(),
      unite: Unite.values.firstWhere((e) => e.name == json['unite']),
      quantiteDisponible: json['quantite_disponible'],
      statut: StatutProduit.values.firstWhere((e) => e.name == json['statut']),
      dateCreation: DateTime.parse(json['date_creation']),
      fellah: json['fellah'] != null ? Utilisateur.fromJson(json['fellah']) : null,
      categorie: json['categorie'] != null ? Categorie.fromJson(json['categorie']) : null,
      photos: (json['photos'] as List<dynamic>? ?? [])
          .map((p) => PhotoProduit.fromJson(p))
          .toList(),
    );
  }
}
class PhotoProduit {
  final int id;
  final String url;
  final int ordre;

  PhotoProduit({required this.id, required this.url, required this.ordre});

  factory PhotoProduit.fromJson(Map<String, dynamic> json) {
    return PhotoProduit(
      id: json['id'],
      url: json['url'],
      ordre: json['ordre'],
    );
  }
}

class AvisProduit {
  final int id;
  final int note;
  final String? commentaire;
  final DateTime dateCreation;
  final Utilisateur? client;

  AvisProduit({
    required this.id,
    required this.note,
    this.commentaire,
    required this.dateCreation,
    this.client,
  });

  factory AvisProduit.fromJson(Map<String, dynamic> json) {
    return AvisProduit(
      id: json['id'],
      note: json['note'],
      commentaire: json['commentaire'],
      dateCreation: DateTime.parse(json['date_creation']),
      client: json['client'] != null ? Utilisateur.fromJson(json['client']) : null,
    );
  }
}
class Categorie {
  final int id;
  final String nom;
  final String? icone;

  Categorie({required this.id, required this.nom, this.icone});

  factory Categorie.fromJson(Map<String, dynamic> json) {
    return Categorie(
      id: json['id'],
      nom: json['nom'],
      icone: json['icone'],
    );
  }
}
class AvisFellah {
  final int id;
  final int note;
  final String? commentaire;
  final DateTime dateCreation;
  final Utilisateur? client;
  final Utilisateur? fellah;

  AvisFellah({
    required this.id,
    required this.note,
    this.commentaire,
    required this.dateCreation,
    this.client,
    this.fellah,
  });

  factory AvisFellah.fromJson(Map<String, dynamic> json) => AvisFellah(
    id: json['id'],
    note: json['note'],
    commentaire: json['commentaire'],
    dateCreation: DateTime.parse(json['date_creation']),
    client: json['client'] != null
        ? Utilisateur.fromJson(json['client'])
        : null,
    fellah: json['fellah'] != null
        ? Utilisateur.fromJson(json['fellah'])
        : null,
  );
}

// ─── NOTIFICATION ─────────────────────────────────────
class AppNotification {
  final int id;
  final TypeNotif type;
  final String message;
  final StatutNotif statut;
  final DateTime dateEnvoi;
  final Commande? commande;

  AppNotification({
    required this.id,
    required this.type,
    required this.message,
    required this.statut,
    required this.dateEnvoi,
    this.commande,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) =>
      AppNotification(
        id: json['id'],
        type: TypeNotif.values.firstWhere((e) => e.name == json['type']),
        message: json['message'],
        statut:
        StatutNotif.values.firstWhere((e) => e.name == json['statut']),
        dateEnvoi: DateTime.parse(json['date_envoi']),
        commande: json['commande'] != null
            ? Commande.fromJson(json['commande'])
            : null,
      );
}*/
// lib/features/farmer/screens/Product.dart

import '../../auth/models/utilisateur_model.dart';

import '../../../core/utils/json_utils.dart';
import '../../client/models/categorie_model.dart';
import '../../client/models/commande_model.dart';

class Produit {
  final int id;
  final String nom;
  final String? description;
  final double prix;
  final Unite unite;
  final int quantiteDisponible;
  final StatutProduit statut;
  final DateTime dateCreation;
  final Utilisateur? fellah;
  final Categorie? categorie;
  final List<PhotoProduit> photos;

  Produit({
    required this.id,
    required this.nom,
    this.description,
    required this.prix,
    required this.unite,
    required this.quantiteDisponible,
    required this.statut,
    required this.dateCreation,
    this.fellah,
    this.categorie,
    this.photos = const [],
  });

  factory Produit.fromJson(Map<String, dynamic> json) {
    final status = _normalizeProductStatus(json['statut'] ?? json['status']);
    return Produit(
      id: parseInt(json['id']),
      nom: json['nom'] ?? json['name'] ?? '',
      description: json['description'],
      prix: parseDouble(json['prix'] ?? json['price']),

      // ✅ Backend envoie "KG" pas "kg"
      unite: Unite.values.firstWhere(
        (e) => e.name == '${json['unite'] ?? json['unit']}'.toUpperCase(),
        orElse: () => Unite.KG,
      ),

      // ✅ Backend envoie "quantiteDisponible" pas "quantite_disponible"
      quantiteDisponible: parseInt(
        json['quantiteDisponible'] ??
            json['quantite_disponible'] ??
            json['stock'],
      ),

      // ✅ orElse pour éviter crash si valeur inconnue
      statut: StatutProduit.values.firstWhere(
        (e) => e.name == status,
        orElse: () => StatutProduit.ACTIF,
      ),

      // ✅ Backend envoie "dateCreation" pas "date_creation"
      dateCreation: parseDate(
        json['dateCreation'] ?? json['date_creation'] ?? json['createdAt'],
      ),

      // ✅ Backend envoie fellahId + nomFellah (pas un objet fellah complet)
      fellah: json['fellahId'] != null
          ? Utilisateur(
              id: parseInt(json['fellahId']),
              nom: json['nomFellah'] ?? json['farmer'] ?? 'Inconnu',
              telephone: '',
              role: Role.FELLAH,
              actif: true,
              dateCreation: DateTime.now(),
            )
          : json['fellah'] != null
          ? Utilisateur.fromJson(json['fellah'])
          : null,

      // ✅ Backend envoie categorieId + nomCategorie (pas un objet categorie complet)
      // ✅ Corrigé — récupère icone depuis le backend
      categorie: json['categorieId'] != null
          ? Categorie(
              id: parseInt(json['categorieId']),
              nom: json['nomCategorie'] ?? json['category'] ?? '',
              icone: json['icone'], // ← ajoute le champ icone
            )
          : json['categorie'] != null
          ? Categorie.fromJson(json['categorie'])
          : null,

      // ✅ Photos avec publicId et principale en plus
      photos: (json['photos'] as List<dynamic>? ?? [])
          .map((p) => PhotoProduit.fromJson(p))
          .toList(),
    );
  }
}

String _normalizeProductStatus(dynamic value) {
  switch ('${value ?? 'ACTIF'}'.toUpperCase()) {
    case 'ACTIVE':
    case 'ACTIF':
      return 'ACTIF';
    case 'EPUISE':
    case 'ÉPUISÉ':
    case 'OUT_OF_STOCK':
      return 'EPUISE';
    case 'INACTIVE':
    case 'SUSPENDED':
    case 'SUSPENDU':
      return 'SUSPENDU';
    default:
      return 'ACTIF';
  }
}

// ✅ PhotoProduit avec publicId et principale
class PhotoProduit {
  final int id;
  final String url;
  final int ordre;
  final String? publicId;
  final bool principale;

  PhotoProduit({
    required this.id,
    required this.url,
    required this.ordre,
    this.publicId,
    this.principale = false,
  });

  factory PhotoProduit.fromJson(Map<String, dynamic> json) {
    return PhotoProduit(
      id: json['id'],
      url: json['url'] ?? json['photoPrincipale'] ?? '',
      ordre: json['ordre'] ?? 0,
      publicId: json['publicId'],
      principale: json['principale'] ?? false,
    );
  }

  // ✅ helper pour avoir la photo principale en premier
  static List<PhotoProduit> sortByOrdre(List<PhotoProduit> photos) {
    final sorted = List<PhotoProduit>.from(photos);
    sorted.sort((a, b) => a.ordre.compareTo(b.ordre));

    return sorted;
  }

  // lib/core/dto/categorie_dto.dart
}
