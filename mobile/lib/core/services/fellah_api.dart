import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';

import '../models/api_models.dart';
import '../network/api_client.dart';

class FellahApi {
  FellahApi._();

  static final instance = FellahApi._();

  Dio get _dio => ApiClient.instance.dio;

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await _dio.post(
      '/api/auth/login',
      data: {'email': email, 'password': password},
    );
    return (response.data as Map).cast<String, dynamic>();
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String role,
  }) async {
    final response = await _dio.post(
      '/api/auth/register',
      data: {
        'nom': name,
        'email': email,
        'telephone': phone,
        'password': password,
        'role': role,
      },
    );
    return (response.data as Map).cast<String, dynamic>();
  }

  Future<UserProfile> profile() async {
    final response = await _dio.get('/api/auth/profile');
    return UserProfile.fromJson((response.data as Map).cast<String, dynamic>());
  }

  Future<void> logout() async {
    try {
      await _dio.post('/api/auth/logout');
    } catch (_) {
      // Backend logout is best-effort; local token removal is the real logout.
    }
  }

  Future<List<Category>> categories() async {
    final response = await _dio.get('/api/v1/categories');
    return (response.data as List)
        .whereType<Map>()
        .map((item) => Category.fromJson(item.cast<String, dynamic>()))
        .toList();
  }

  Future<List<Product>> products({
    String? query,
    int? categoryId,
    int page = 0,
    int size = 40,
  }) async {
    final hasSearch =
        (query != null && query.trim().isNotEmpty) ||
        (categoryId != null && categoryId > 0);
    final response = await _dio.get(
      hasSearch ? '/api/v1/produits/recherche' : '/api/v1/produits',
      queryParameters: {
        'page': page,
        'size': size,
        if (query != null && query.trim().isNotEmpty) 'nom': query.trim(),
        if (categoryId != null && categoryId > 0) 'categorieId': categoryId,
      },
    );
    return pageItems(response.data)
        .whereType<Map>()
        .map((item) => Product.fromJson(item.cast<String, dynamic>()))
        .toList();
  }

  Future<Product> product(int id) async {
    final response = await _dio.get('/api/v1/produits/$id');
    return Product.fromJson((response.data as Map).cast<String, dynamic>());
  }

  Future<Cart> cart() async {
    final response = await _dio.get('/api/v1/client/panier');
    return Cart.fromJson((response.data as Map).cast<String, dynamic>());
  }

  Future<Cart> addToCart(int productId, int quantity) async {
    final response = await _dio.post(
      '/api/v1/client/panier/ajouter',
      data: {'produitId': productId, 'quantite': quantity},
    );
    return Cart.fromJson((response.data as Map).cast<String, dynamic>());
  }

  Future<Cart> updateCartQuantity(int productId, int quantity) async {
    final response = await _dio.patch(
      '/api/v1/client/panier/produits/$productId/quantite',
      queryParameters: {'quantite': quantity},
    );
    return Cart.fromJson((response.data as Map).cast<String, dynamic>());
  }

  Future<Cart> removeFromCart(int productId) async {
    final response = await _dio.delete(
      '/api/v1/client/panier/produits/$productId',
    );
    return Cart.fromJson((response.data as Map).cast<String, dynamic>());
  }

  Future<void> clearCart() async {
    await _dio.delete('/api/v1/client/panier/vider');
  }

  Future<Order> createOrder({
    required String address,
    required String city,
  }) async {
    final response = await _dio.post(
      '/api/v1/commandes',
      data: {'adresseLivraison': address, 'villeLivraison': city},
    );
    return Order.fromJson((response.data as Map).cast<String, dynamic>());
  }

  Future<List<Order>> clientOrders() async {
    final response = await _dio.get(
      '/api/v1/commandes/mes-commandes',
      queryParameters: {'page': 0, 'size': 50},
    );
    return _ordersFromPage(response.data);
  }

  Future<List<Order>> fellahOrders() async {
    final response = await _dio.get(
      '/api/v1/commandes/recues',
      queryParameters: {'page': 0, 'size': 50},
    );
    return _ordersFromPage(response.data);
  }

  Future<Order> cancelOrder(int id) async {
    final response = await _dio.patch('/api/v1/commandes/$id/annuler');
    return Order.fromJson((response.data as Map).cast<String, dynamic>());
  }

  Future<Order> acceptOrder(int id) =>
      _patchOrder('/api/v1/commandes/$id/accepter');

  Future<Order> shipOrder(int id) =>
      _patchOrder('/api/v1/commandes/$id/expedier');

  Future<Order> deliverOrder(int id) =>
      _patchOrder('/api/v1/commandes/$id/livrer');

  Future<Order> refuseOrder(int id, String reason) async {
    final response = await _dio.patch(
      '/api/v1/commandes/$id/refuser',
      data: {'motifRefus': reason},
    );
    return Order.fromJson((response.data as Map).cast<String, dynamic>());
  }

  Future<List<Product>> myProducts() async {
    final response = await _dio.get(
      '/api/v1/produits/mes-produits',
      queryParameters: {'page': 0, 'size': 80},
    );
    return pageItems(response.data)
        .whereType<Map>()
        .map((item) => Product.fromJson(item.cast<String, dynamic>()))
        .toList();
  }

  Future<Product> createProduct({
    required String name,
    required String description,
    required double price,
    required String unit,
    required int quantity,
    required int categoryId,
    List<XFile> images = const [],
  }) async {
    final payload = {
      'nom': name,
      'description': description,
      'prix': price,
      'unite': unit,
      'quantiteDisponible': quantity,
      'categorieId': categoryId,
    };

    final Response<dynamic> response;
    if (images.isEmpty) {
      response = await _dio.post('/api/v1/produits', data: payload);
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
      final form = FormData.fromMap({
        'produit': MultipartFile.fromString(
          jsonEncode(payload),
          contentType: DioMediaType('application', 'json'),
          filename: 'produit.json',
        ),
        'photos': photos,
      });
      response = await _dio.post('/api/v1/produits', data: form);
    }

    return Product.fromJson((response.data as Map).cast<String, dynamic>());
  }

  Future<Product> updateProduct({
    required int id,
    required String name,
    required String description,
    required double price,
    required String unit,
    required int quantity,
    required int categoryId,
  }) async {
    final response = await _dio.put(
      '/api/v1/produits/$id',
      data: {
        'nom': name,
        'description': description,
        'prix': price,
        'unite': unit,
        'quantiteDisponible': quantity,
        'categorieId': categoryId,
      },
    );
    return Product.fromJson((response.data as Map).cast<String, dynamic>());
  }

  Future<Product> changeProductStatus(int id, String status) async {
    final response = await _dio.patch(
      '/api/v1/produits/$id/statut',
      queryParameters: {'statut': status},
    );
    return Product.fromJson((response.data as Map).cast<String, dynamic>());
  }

  Future<void> deleteProduct(int id) async {
    await _dio.delete('/api/v1/produits/$id');
  }

  List<Order> _ordersFromPage(dynamic data) {
    return pageItems(data)
        .whereType<Map>()
        .map((item) => Order.fromJson(item.cast<String, dynamic>()))
        .toList();
  }

  Future<Order> _patchOrder(String path) async {
    final response = await _dio.patch(path);
    return Order.fromJson((response.data as Map).cast<String, dynamic>());
  }
}
