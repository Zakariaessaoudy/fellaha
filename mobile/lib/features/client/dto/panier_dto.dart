class PanierResponseDTO {
  final int id;
  final int clientId;
  final List<LignePanierDTO> lignes;
  final double montantTotal;
  final int nombreArticles;

  PanierResponseDTO({
    required this.id,
    required this.clientId,
    required this.lignes,
    required this.montantTotal,
    required this.nombreArticles,
  });

  factory PanierResponseDTO.fromJson(Map<String, dynamic> json) {
    return PanierResponseDTO(
      id: json['id'] ?? 0,
      clientId: json['clientId'] ?? 0,
      lignes: (json['lignes'] as List? ?? [])
          .map((item) => LignePanierDTO.fromJson(item))
          .toList(),
      montantTotal: (json['total'] ?? 0).toDouble(),
      nombreArticles: json['nombreArticles'] ?? 0,
    );
  }
}

class LignePanierDTO {
  final int id;
  final int produitId;
  final String nomProduit;
  final String? imageProduit; // Contiendra l'URL finale trouvée
  final String? fellahNom;
  final double prixUnitaire;
  final int quantite;
  final double sousTotal;
  final String? uniteProduit;

  LignePanierDTO({
    required this.id,
    required this.produitId,
    required this.nomProduit,
    this.imageProduit,
    this.fellahNom,
    required this.prixUnitaire,
    required this.quantite,
    required this.sousTotal,
    this.uniteProduit,
  });

  factory LignePanierDTO.fromJson(Map<String, dynamic> json) {
    // 🔍 Sécurisation des clés : On teste toutes les variantes possibles envoyées par l'API
    String? urlTrouvee = json['imageProduit']
        ?? json['image_produit']
        ?? json['imageUrl']
        ?? json['photoUrl']
        ?? json['image'];

    return LignePanierDTO(
      id: json['id'] ?? 0,
      produitId: json['produitId'] ?? 0,
      nomProduit: json['nomProduit'] ?? 'Produit inconnu',
      imageProduit: urlTrouvee, // On affecte l'URL correspondante
      fellahNom: json['fellahNom'],
      prixUnitaire: (json['prixUnitaire'] ?? 0).toDouble(),
      quantite: json['quantite'] ?? 0,
      sousTotal: (json['sousTotal'] ?? 0).toDouble(),
      uniteProduit: json['uniteProduit'],
    );
  }
}

class LignePanierRequestDTO {
  final int produitId;
  final int quantite;

  LignePanierRequestDTO({required this.produitId, required this.quantite});

  Map<String, dynamic> toJson() => {
    'produitId': produitId,
    'quantite': quantite,
  };
}