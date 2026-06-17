import '../dto/panier_dto.dart';
import 'api_client.dart';

class PanierService {
  static const String _base = '/api/v1/client/panier';

  static Future<PanierResponseDTO> getMonPanier() async {
    final r = await ApiClient.instance.get(_base);
    return PanierResponseDTO.fromJson(r.data);
  }

  static Future<PanierResponseDTO> ajouterProduit({
    required int produitId,
    required int quantite,
  }) async {
    final r = await ApiClient.instance.post(
      '$_base/ajouter',
      data: {'produitId': produitId, 'quantite': quantite},
    );
    return PanierResponseDTO.fromJson(r.data);
  }

  static Future<PanierResponseDTO> modifierQuantite({
    required int produitId,
    required int quantite,
  }) async {
    final r = await ApiClient.instance.patch(
      '$_base/produits/$produitId/quantite',
      queryParameters: {'quantite': quantite},
    );
    return PanierResponseDTO.fromJson(r.data);
  }

  static Future<PanierResponseDTO> supprimerProduit({
    required int produitId,
  }) async {
    final r = await ApiClient.instance.delete('$_base/produits/$produitId');
    return PanierResponseDTO.fromJson(r.data);
  }

  static Future<PanierResponseDTO> viderPanier() async {
    final r = await ApiClient.instance.delete('$_base/vider');

    if (r.data != null) {
      return PanierResponseDTO.fromJson(r.data);
    }
    return PanierResponseDTO(
      id: 0,
      clientId: 0,
      lignes: [],
      montantTotal: 0.0,
      nombreArticles: 0,
    );
  }
}
