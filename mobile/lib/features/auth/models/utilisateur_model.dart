import '../../client/models/commande_model.dart';

class Utilisateur {
  final int id;
  final String telephone;
  final String? email;
  final String nom;
  final Role role;
  final String? localisation;
  final String? photoUrl;
  final String? description;
  final bool actif;
  final DateTime dateCreation;

  Utilisateur({
    required this.id,
    required this.telephone,
    this.email,
    required this.nom,
    required this.role,
    this.localisation,
    this.photoUrl,
    this.description,
    required this.actif,
    required this.dateCreation,
  });

  factory Utilisateur.fromJson(Map<String, dynamic> json) {
    return Utilisateur(
      id: json['id'],
      telephone: json['telephone'],
      email: json['email'],
      nom: json['nom'],
      role: Role.values.firstWhere((e) => e.name == json['role']),
      localisation: json['localisation'],
      photoUrl: json['photo_url'],
      description: json['description'],
      actif: json['actif'],
      dateCreation: DateTime.parse(json['date_creation']),
    );
  }
}