import '../../features/client/dto/panier_dto.dart';
import '../../features/client/models/commande_model.dart';
import '../../features/client/services/api_client.dart';
import '../utils/json_utils.dart';
import '../models/model.dart';
import '../models/order_status.dart';
import 'api_service.dart';

class BackendApiService implements ApiService {
  @override
  Future<CartModel> fetchCart() async {
    final response = await ApiClient.instance.get('/api/v1/client/panier');
    final panier = PanierResponseDTO.fromJson(response.data);

    return CartModel(
      items: panier.lignes
          .map(
            (ligne) => CartItemModel(
              id: ligne.id.toString(),
              productId: ligne.produitId.toString(),
              productName: ligne.nomProduit,
              farmerName: ligne.fellahNom ?? '',
              price: ligne.prixUnitaire,
              unit: ligne.uniteProduit ?? 'kg',
              quantity: ligne.quantite,
              imageUrl: ligne.imageProduit,
            ),
          )
          .toList(),
    );
  }

  @override
  Future<DashboardStats> fetchDashboardStats() async {
    final orders = await fetchOrders();
    final products = await fetchMyProducts();
    final today = DateTime.now();

    final todayOrders = orders.where((order) {
      final created = order.createdAt;
      return created.year == today.year &&
          created.month == today.month &&
          created.day == today.day;
    }).length;

    return DashboardStats(
      todayOrders: todayOrders,
      activeProducts: products.where((product) => product.isActive).length,
      averageRating: 0,
    );
  }

  @override
  Future<List<OrderModel>> fetchOrders() async {
    final response = await ApiClient.instance.get(
      '/api/v1/commandes/recues',
      queryParameters: {'page': 0, 'size': 50},
    );

    final content = _pageContent(response.data);
    return content.map((json) {
      final commande = Commande.fromJson(json);
      return OrderModel(
        id: commande.id.toString(),
        clientName: commande.client?.nom ?? json['nomClient'] ?? '',
        articleCount: commande.lignes.length,
        total: commande.montantTotal,
        status: _orderStatus(commande.statut).apiValue,
        createdAt: commande.dateCreation,
      );
    }).toList();
  }

  @override
  Future<List<ProductModel>> fetchMyProducts() async {
    final response = await ApiClient.instance.get(
      '/api/v1/produits/mes-produits',
      queryParameters: {'page': 0, 'size': 50},
    );

    return _pageContent(response.data).map((json) {
      final photos = json['photos'] as List<dynamic>? ?? [];
      final firstPhoto = photos.isNotEmpty
          ? photos.first as Map<String, dynamic>
          : null;
      final status = '${json['statut'] ?? json['status'] ?? ''}'.toUpperCase();

      return ProductModel(
        id: '${json['id'] ?? ''}',
        name: json['nom'] ?? '',
        category: json['nomCategorie'] ?? '',
        price: parseDouble(json['prix']),
        unit: json['unite'] ?? 'KG',
        quantity: parseInt(json['quantiteDisponible']),
        harvestDate: DateTime.tryParse(json['dateCreation'] ?? ''),
        description: json['description'] ?? '',
        imageUrl: firstPhoto?['url'] ?? json['photoPrincipale'],
        isActive: status == 'ACTIF' || status == 'ACTIVE',
        categoryId: parseInt(json['categorieId']),
      );
    }).toList();
  }

  List<Map<String, dynamic>> _pageContent(dynamic data) {
    return listFromPage(data);
  }

  OrderStatus _orderStatus(StatutCommande statut) {
    switch (statut) {
      case StatutCommande.ACCEPTEE:
      case StatutCommande.EXPEDIEE:
        return OrderStatus.acceptee;
      case StatutCommande.LIVREE:
        return OrderStatus.livree;
      case StatutCommande.REFUSEE:
      case StatutCommande.ANNULEE:
        return OrderStatus.annulee;
      case StatutCommande.EN_ATTENTE:
        return OrderStatus.enAttente;
    }
  }
}
