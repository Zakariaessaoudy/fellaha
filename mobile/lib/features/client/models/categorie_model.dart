class Categorie {
  final int id;
  final String nom;
  final String? icone;

  Categorie({
    required this.id,
    required this.nom,
    this.icone,
  });

  factory Categorie.fromJson(Map<String, dynamic> json) => Categorie(
    id: json['id'],
    nom: json['nom'],
    icone: json['icone'],
  );
}