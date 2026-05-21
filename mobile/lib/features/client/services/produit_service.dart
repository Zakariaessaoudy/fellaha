
import '../../farmer/screens/Product.dart';
import 'api_client.dart';

class ProduitService {
  static Future<List<Produit>> listerActifs({int page = 0, int size = 20}) async {
    final r = await ApiClient.instance.get(
      '/api/v1/produits',
      queryParameters: {'page': page, 'size': size},
    );
    return (r.data['content'] as List).map((j) => Produit.fromJson(j)).toList();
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
    return (r.data['content'] as List).map((j) => Produit.fromJson(j)).toList();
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
    return (r.data['content'] as List).map((j) => Produit.fromJson(j)).toList();
  }

  static Future<Produit> getById(int id) async {
    final r = await ApiClient.instance.get('/api/v1/produits/$id');
    return Produit.fromJson(r.data);
  }
}