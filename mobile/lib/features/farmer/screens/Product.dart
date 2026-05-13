import '../../auth/models/utilisateur_model.dart';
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
}