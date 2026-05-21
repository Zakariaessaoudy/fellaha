/*import 'package:dio/dio.dart';

import '../models/commande_model.dart';
import 'api_client.dart';

class CommandeService {
  static const String baseUrl = "http://127.0.0.1:8081/api/v1/commandes";
  // ── POST /api/v1/commandes ────────────────────────
  static Future<void> passerCommande({
    required String adresseLivraison,
    required String villeLivraison,
    required String telephone,
  }) async {
    final dio = Dio(); // Ou utilise ton client configuré avec les Interceptors pour le Token

    try {
      final response = await dio.post(
        baseUrl,
        data: {
          "adresseLivraison": adresseLivraison,
          "villeLivraison": villeLivraison,
          "telephone": telephone,
        },
        // Optionnel: Ajoute tes headers de sécurité si ton API est protégée
        options: Options(
          headers: {
            "Content-Type": "application/json",
            "Accept": "application/json",
          },
        ),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception("Échec de la création de la commande: ${response.statusCode}");
      }
    } catch (e) {
      print("Erreur fatale CommandeService: $e");
      rethrow;
    }
  }


  // ── GET /mes-commandes ────────────────────────────
  static Future<List<Commande>> mesCommandes() async {
    // Remplacement de _dio par ApiClient.instance
    final response = await ApiClient.instance.get('/api/v1/commandes/mes-commandes');

    // Récupération sécurisée du contenu paginé de Spring Boot
    final List<dynamic> rawList = response.data['content'] ?? [];

    return rawList.map((json) => Commande.fromJson(json)).toList();
  }

  // ── GET /{id} ─────────────────────────────────────
  static Future<Commande> getById(int id) async {
    final response = await ApiClient.instance.get('/api/v1/commandes/$id');
    return Commande.fromJson(response.data);
  }

  // ── PATCH /{id}/annuler ───────────────────────────
  static Future<Commande> annuler(int id) async {
    final response = await ApiClient.instance.patch(
      '/api/v1/commandes/$id/annuler',
    );
    return Commande.fromJson(response.data);
  }

  // ── PATCH /{id}/lignes/{produitId}/quantite ───────
  static Future<Commande> modifierQuantite({
    required int commandeId,
    required int produitId,
    required int quantite,
  }) async {
    final response = await ApiClient.instance.patch(
      '/api/v1/commandes/$commandeId/lignes/$produitId/quantite',
      queryParameters: {'quantite': quantite},
    );
    return Commande.fromJson(response.data);
  }

  // ── FELLAH : GET /recues ──────────────────────────
  static Future<List<Commande>> commandesRecues({
    int page = 0,
    int size = 20,
  }) async {
    final response = await ApiClient.instance.get(
      '/api/v1/commandes/recues',
      queryParameters: {'page': page, 'size': size},
    );

    // Protection supplémentaire avec un fallback sur liste vide au cas où
    final List<dynamic> content = response.data['content'] ?? [];
    return content.map((j) => Commande.fromJson(j)).toList();
  }

  // ── FELLAH : PATCH /{id}/accepter ─────────────────
  static Future<Commande> accepter(int id) async {
    final response = await ApiClient.instance.patch(
      '/api/v1/commandes/$id/accepter',
    );
    return Commande.fromJson(response.data);
  }

  // ── FELLAH : PATCH /{id}/refuser ──────────────────
  static Future<Commande> refuser(int id, String motif) async {
    final response = await ApiClient.instance.patch(
      '/api/v1/commandes/$id/refuser',
      data: {'motifRefus': motif},
    );
    return Commande.fromJson(response.data);
  }

  // ── FELLAH : PATCH /{id}/expedier ─────────────────
  static Future<Commande> expedier(int id) async {
    final response = await ApiClient.instance.patch(
      '/api/v1/commandes/$id/expedier',
    );
    return Commande.fromJson(response.data);
  }

  // ── FELLAH : PATCH /{id}/livrer ───────────────────
  static Future<Commande> livrer(int id) async {
    final response = await ApiClient.instance.patch(
      '/api/v1/commandes/$id/livrer',
    );
    return Commande.fromJson(response.data);
  }
}*/
import 'package:dio/dio.dart';
import '../models/commande_model.dart';
import 'api_client.dart';

class CommandeService {
  static const String baseUrl = "/api/v1/commandes";



  // ── POST /api/v1/commandes ────────────────────────
  static Future<void> passerCommande({
    required String adresseLivraison,
    required String villeLivraison,
  }) async {
    try {
      // ✅ Utilisation de ApiClient.instance pour passer la sécurité et envoyer le Token JWT
      final response = await ApiClient.instance.post(
        baseUrl,
        data: {
          "adresseLivraison": adresseLivraison,
          "villeLivraison": villeLivraison,

        },
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception("Échec de la création de la commande: ${response.statusCode}");
      }
    } catch (e) {
      print("Erreur fatale CommandeService: $e");
      rethrow;
    }
  }
  // ── GET /mes-commandes ────────────────────────────
  static Future<List<Commande>> mesCommandes() async {
    final response = await ApiClient.instance.get('$baseUrl/mes-commandes');
    final List<dynamic> rawList = response.data['content'] ?? [];
    return rawList.map((json) => Commande.fromJson(json)).toList();
  }

  // ── GET /{id} ─────────────────────────────────────
  static Future<Commande> getById(int id) async {
    final response = await ApiClient.instance.get('$baseUrl/$id');
    return Commande.fromJson(response.data);
  }

  // ── PATCH /{id}/annuler ───────────────────────────
  static Future<Commande> annuler(int id) async {
    final response = await ApiClient.instance.patch('$baseUrl/$id/annuler');
    return Commande.fromJson(response.data);
  }

  // ── PATCH /{id}/lignes/{produitId}/quantite ───────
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

  // ── FELLAH : GET /recues ──────────────────────────
  static Future<List<Commande>> commandesRecues({int page = 0, int size = 20}) async {
    final response = await ApiClient.instance.get(
      '$baseUrl/recues',
      queryParameters: {'page': page, 'size': size},
    );
    final List<dynamic> content = response.data['content'] ?? [];
    return content.map((j) => Commande.fromJson(j)).toList();
  }

  // ── FELLAH : PATCH /{id}/accepter ─────────────────
  static Future<Commande> accepter(int id) async {
    final response = await ApiClient.instance.patch('$baseUrl/$id/accepter');
    return Commande.fromJson(response.data);
  }

  // ── FELLAH : PATCH /{id}/refuser ──────────────────
  static Future<Commande> refuser(int id, String motif) async {
    final response = await ApiClient.instance.patch(
      '$baseUrl/$id/refuser',
      data: {'motifRefus': motif},
    );
    return Commande.fromJson(response.data);
  }

  // ── FELLAH : PATCH /{id}/expedier ─────────────────
  static Future<Commande> expedier(int id) async {
    final response = await ApiClient.instance.patch('$baseUrl/$id/expedier');
    return Commande.fromJson(response.data);
  }

  // ── FELLAH : PATCH /{id}/livrer ───────────────────
  static Future<Commande> livrer(int id) async {
    final response = await ApiClient.instance.patch('$baseUrl/$id/livrer');
    return Commande.fromJson(response.data);
  }
}