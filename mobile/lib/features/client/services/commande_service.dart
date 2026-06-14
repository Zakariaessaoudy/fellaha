import '../models/commande_model.dart';
import 'api_client.dart';

class CommandeService {
  static const String baseUrl = '/api/v1/commandes';

  static Future<void> passerCommande({
    required String adresseLivraison,
    required String villeLivraison,
  }) async {
    final response = await ApiClient.instance.post(
      baseUrl,
      data: {
        'adresseLivraison': adresseLivraison,
        'villeLivraison': villeLivraison,
      },
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(
        'Echec de la creation de la commande: ${response.statusCode}',
      );
    }
  }

  static Future<List<Commande>> mesCommandes() async {
    final response = await ApiClient.instance.get('$baseUrl/mes-commandes');
    final List<dynamic> rawList = response.data['content'] ?? [];
    return rawList.map((json) => Commande.fromJson(json)).toList();
  }

  static Future<Commande> getById(int id) async {
    final response = await ApiClient.instance.get('$baseUrl/$id');
    return Commande.fromJson(response.data);
  }

  static Future<Commande> annuler(int id) async {
    final response = await ApiClient.instance.patch('$baseUrl/$id/annuler');
    return Commande.fromJson(response.data);
  }

  static Future<Commande> modifierQuantite({
    required int commandeId,
    required int produitId,
    required int quantite,
  }) async {
    final response = await ApiClient.instance.patch(
      '$baseUrl/$commandeId/lignes/$produitId/quantite',
      queryParameters: {'quantite': quantite},
    );
    return Commande.fromJson(response.data);
  }

  static Future<List<Commande>> commandesRecues({
    int page = 0,
    int size = 20,
  }) async {
    final response = await ApiClient.instance.get(
      '$baseUrl/recues',
      queryParameters: {'page': page, 'size': size},
    );
    final List<dynamic> content = response.data['content'] ?? [];
    return content.map((json) => Commande.fromJson(json)).toList();
  }

  static Future<Commande> accepter(int id) async {
    final response = await ApiClient.instance.patch('$baseUrl/$id/accepter');
    return Commande.fromJson(response.data);
  }

  static Future<Commande> refuser(int id, String motif) async {
    final response = await ApiClient.instance.patch(
      '$baseUrl/$id/refuser',
      data: {'motifRefus': motif},
    );
    return Commande.fromJson(response.data);
  }

  static Future<Commande> expedier(int id) async {
    final response = await ApiClient.instance.patch('$baseUrl/$id/expedier');
    return Commande.fromJson(response.data);
  }

  static Future<Commande> livrer(int id) async {
    final response = await ApiClient.instance.patch('$baseUrl/$id/livrer');
    return Commande.fromJson(response.data);
  }
}
