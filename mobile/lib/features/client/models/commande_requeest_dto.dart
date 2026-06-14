// lib/features/client/dto/commande_request_dto.dart
class CommandeRequestDTO {
  final String adresseLivraison;
  final String villeLivraison;
  final String telephone;

  CommandeRequestDTO({
    required this.adresseLivraison,
    required this.villeLivraison,
    required this.telephone,
  });

  Map<String, dynamic> toJson() => {
    'adresseLivraison': adresseLivraison,
    'villeLivraison': villeLivraison,
    'telephone': telephone,
  };
}