import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';

import '../../farmer/screens/Product.dart';
import '../../../core/utils/json_utils.dart';
import 'api_client.dart';

class ProduitService {
  static Future<List<Produit>> listerActifs({
    int page = 0,
    int size = 20,
  }) async {
    final r = await ApiClient.instance.get(
      '/api/v1/produits',
      queryParameters: {'page': page, 'size': size},
    );
    return listFromPage(r.data).map((j) => Produit.fromJson(j)).toList();
  }

  static Future<List<Produit>> parCategorie({
    required int categorieId,
    int page = 0,
    int size = 20,
  }) async {
    final r = await ApiClient.instance.get(
      '/api/v1/produits/categorie/$categorieId',
      queryParameters: {'page': page, 'size': size},
    );
    return listFromPage(r.data).map((j) => Produit.fromJson(j)).toList();
  }

  static Future<List<Produit>> rechercher({
    String? nom,
    int? categorieId,
    double? prixMin,
    double? prixMax,
    String? localisation,
    int page = 0,
    int size = 20,
  }) async {
    final r = await ApiClient.instance.get(
      '/api/v1/produits/recherche',
      queryParameters: {
        'page': page,
        'size': size,
        if (nom != null && nom.isNotEmpty) 'nom': nom,
        if (categorieId != null) 'categorieId': categorieId,
        if (prixMin != null) 'prixMin': prixMin,
        if (prixMax != null) 'prixMax': prixMax,
        if (localisation != null && localisation.isNotEmpty)
          'localisation': localisation,
      },
    );
    return listFromPage(r.data).map((j) => Produit.fromJson(j)).toList();
  }

  static Future<Produit> getById(int id) async {
    final r = await ApiClient.instance.get('/api/v1/produits/$id');
    return Produit.fromJson(r.data);
  }

  static Future<List<Produit>> mesProduits({
    int page = 0,
    int size = 50,
  }) async {
    final r = await ApiClient.instance.get(
      '/api/v1/produits/mes-produits',
      queryParameters: {'page': page, 'size': size},
    );
    return listFromPage(r.data).map((j) => Produit.fromJson(j)).toList();
  }

  static Future<Produit> creer({
    required String nom,
    required String description,
    required double prix,
    required String unite,
    required int quantiteDisponible,
    required int categorieId,
    List<XFile> images = const [],
  }) async {
    final payload = {
      'nom': nom,
      'description': description,
      'prix': prix,
      'unite': unite,
      'quantiteDisponible': quantiteDisponible,
      'categorieId': categorieId,
    };

    final Response<dynamic> r;
    if (images.isEmpty) {
      r = await ApiClient.instance.post('/api/v1/produits', data: payload);
    } else {
      final photos = <MultipartFile>[];
      for (final image in images.take(4)) {
        photos.add(
          await MultipartFile.fromFile(
            image.path,
            filename: image.name.isNotEmpty
                ? image.name
                : image.path.split('/').last,
          ),
        );
      }

      final data = FormData.fromMap({
        'produit': MultipartFile.fromString(
          jsonEncode(payload),
          contentType: DioMediaType('application', 'json'),
          filename: 'produit.json',
        ),
        'photos': photos,
      });

      r = await ApiClient.instance.post('/api/v1/produits', data: data);
    }
    return Produit.fromJson(r.data);
  }

  static Future<Produit> modifier({
    required int id,
    required String nom,
    required String description,
    required double prix,
    required String unite,
    required int quantiteDisponible,
    required int categorieId,
  }) async {
    final r = await ApiClient.instance.put(
      '/api/v1/produits/$id',
      data: {
        'nom': nom,
        'description': description,
        'prix': prix,
        'unite': unite,
        'quantiteDisponible': quantiteDisponible,
        'categorieId': categorieId,
      },
    );
    return Produit.fromJson(r.data);
  }

  static Future<Produit> changerStatut({
    required int id,
    required String statut,
  }) async {
    final r = await ApiClient.instance.patch(
      '/api/v1/produits/$id/statut',
      queryParameters: {'statut': statut},
    );
    return Produit.fromJson(r.data);
  }

  static Future<void> supprimer(int id) async {
    await ApiClient.instance.delete('/api/v1/produits/$id');
  }
}
