/*import 'dart:convert';
import 'package:http/http.dart' as http;
import '../dto/panier_dto.dart';
import 'auth_service.dart';

class PanierService {
  static const String _baseUrl = 'http://localhost:8081/api/v1/client/panier';

  static Future<Map<String, String>> _headers() async {
    final token = await AuthService.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // ── GET /api/v1/client/panier ──────────────────────────
  static Future<PanierResponseDTO> getMonPanier() async {
    final response = await http.get(
      Uri.parse(_baseUrl),
      headers: await _headers(),
    );

    if (response.statusCode == 200) {
      return PanierResponseDTO.fromJson(
        jsonDecode(utf8.decode(response.bodyBytes)),
      );
    }
    throw Exception('Erreur chargement panier: ${response.statusCode}');
  }

  // ── POST /api/v1/client/panier/ajouter ─────────────────
  static Future<PanierResponseDTO> ajouterProduit({
    required int produitId,
    required int quantite,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/ajouter'),
      headers: await _headers(),
      body: jsonEncode({
        'produitId': produitId,
        'quantite': quantite,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return PanierResponseDTO.fromJson(
        jsonDecode(utf8.decode(response.bodyBytes)),
      );
    }
    throw Exception('Impossible d\'ajouter le produit au panier');
  }

  // ── PATCH /api/v1/client/panier/produits/{id}/quantite ──
  static Future<PanierResponseDTO> modifierQuantite({
    required int produitId,
    required int quantite,
  }) async {
    // Correspond exactement à @PatchMapping("/produits/{produitId}/quantite") avec @RequestParam
    final response = await http.patch(
      Uri.parse('$_baseUrl/produits/$produitId/quantite?quantite=$quantite'),
      headers: await _headers(),
    );

    if (response.statusCode == 200) {
      return PanierResponseDTO.fromJson(
        jsonDecode(utf8.decode(response.bodyBytes)),
      );
    }
    throw Exception('Erreur modification de la quantité');
  }

  // ── DELETE /api/v1/client/panier/produits/{id} ─────────
  static Future<PanierResponseDTO> supprimerProduit({
    required int produitId,
  }) async {
    final response = await http.delete(
      Uri.parse('$_baseUrl/produits/$produitId'),
      headers: await _headers(),
    );

    if (response.statusCode == 200) {
      return PanierResponseDTO.fromJson(
        jsonDecode(utf8.decode(response.bodyBytes)),
      );
    }
    throw Exception('Erreur suppression du produit');
  }

  // ── DELETE /api/v1/client/panier/vider ─────────────────
  static Future<void> viderPanier() async {
    final response = await http.delete(
      Uri.parse('$_baseUrl/vider'),
      headers: await _headers(),
    );

    if (response.statusCode != 204 && response.statusCode != 200) {
      throw Exception('Impossible de vider le panier');
    }
  }
}*//*
import 'package:dio/dio.dart';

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
    final dio = Dio();
    try {
      // Modifie l'endpoint selon ce que ton Spring Boot attend (ex: /clear, /delete ou juste DELETE /)
      final response = await dio.delete("$_base/clear");

      if (response.data != null) {
        return PanierResponseDTO.fromJson(response.data);
      }
      return PanierResponseDTO(id: 0, clientId: 0, lignes: [], montantTotal: 0.0, nombreArticles: 0);
    } catch (e) {
      print("Erreur lors du vidage du panier: $e");
      rethrow;
    }
  }
}*/
import 'package:dio/dio.dart';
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

  // ✅ CORRIGÉ : Utilise l'intercepteur sécurisé et tape sur la bonne route backend (/vider)
  static Future<PanierResponseDTO> viderPanier() async {
    try {
      final r = await ApiClient.instance.delete('$_base/vider');

      if (r.data != null) {
        return PanierResponseDTO.fromJson(r.data);
      }
      return PanierResponseDTO(id: 0, clientId: 0, lignes: [], montantTotal: 0.0, nombreArticles: 0);
    } catch (e) {
      print("Erreur lors du vidage du panier: $e");
      rethrow;
    }
  }
}