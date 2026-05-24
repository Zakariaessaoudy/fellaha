import 'order_status.dart';

// ─── DashboardStats ───────────────────────────────────────────────────────────
class DashboardStats {
  final int todayOrders;
  final int activeProducts;
  final double averageRating;

  DashboardStats({
    required this.todayOrders,
    required this.activeProducts,
    required this.averageRating,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> j) => DashboardStats(
        todayOrders: j['today_orders'] ?? 0,
        activeProducts: j['active_products'] ?? 0,
        averageRating: (j['average_rating'] ?? 0).toDouble(),
      );

  // Mock pour dev sans backend
  factory DashboardStats.mock() => DashboardStats(
        todayOrders: 5,
        activeProducts: 23,
        averageRating: 4.8,
      );
}

// ─── OrderModel ───────────────────────────────────────────────────────────────
class OrderModel {
  final String id;
  final String clientName;
  final int articleCount;
  final double total;
  final String status; // pending | accepted | delivered | cancelled
  final DateTime createdAt;

  OrderModel({
    required this.id,
    required this.clientName,
    required this.articleCount,
    required this.total,
    required this.status,
    required this.createdAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> j) => OrderModel(
        id: j['id'] ?? '',
        clientName: j['client_name'] ?? '',
        articleCount: j['article_count'] ?? 0,
        total: (j['total'] ?? 0).toDouble(),
        status: j['status'] ?? OrderStatus.enAttente.apiValue,
        createdAt: DateTime.tryParse(j['created_at'] ?? '') ?? DateTime.now(),
      );

  OrderStatus get statusEnum => OrderStatusHelpers.fromApi(status);

  Map<String, dynamic> toJson() => {
        'id': id,
        'client_name': clientName,
        'article_count': articleCount,
        'total': total,
        'status': status,
        'created_at': createdAt.toIso8601String(),
      };

  static List<OrderModel> mockList() => [
        OrderModel(
          id: 'CMD-20260414-0012',
          clientName: 'Fatima Zahra E.',
          articleCount: 3,
          total: 85.00,
          status: OrderStatus.enAttente.apiValue,
          createdAt: DateTime.now(),
        ),
        OrderModel(
          id: 'CMD-20260414-0008',
          clientName: 'Omar Benjelloun',
          articleCount: 5,
          total: 240.00,
          status: OrderStatus.acceptee.apiValue,
          createdAt: DateTime.now(),
        ),
        OrderModel(
          id: 'CMD-20260413-0941',
          clientName: 'Driss Ait Ahmed',
          articleCount: 2,
          total: 45.50,
          status: OrderStatus.acceptee.apiValue,
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
      ];
}

// ─── ProductModel ─────────────────────────────────────────────────────────────
class ProductModel {
  final String id;
  final String name;
  final String category;
  final double price;
  final String unit;
  final int quantity;
  final DateTime? harvestDate;
  final String description;
  final String? imageUrl;
  final bool isActive;

  ProductModel({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.unit,
    required this.quantity,
    this.harvestDate,
    required this.description,
    this.imageUrl,
    this.isActive = true,
  });

  factory ProductModel.fromJson(Map<String, dynamic> j) => ProductModel(
        id: j['id'] ?? '',
        name: j['name'] ?? '',
        category: j['category'] ?? '',
        price: (j['price'] ?? 0).toDouble(),
        unit: j['unit'] ?? 'kg',
        quantity: j['quantity'] ?? 0,
        harvestDate: j['harvest_date'] != null
            ? DateTime.tryParse(j['harvest_date'])
            : null,
        description: j['description'] ?? '',
        imageUrl: j['image_url'],
        isActive: j['is_active'] ?? true,
      );
}

// ─── CartItemModel ────────────────────────────────────────────────────────────
class CartItemModel {
  final String id;
  final String productId;
  final String productName;
  final String farmerName;
  final double price;
  final String unit;
  int quantity;
  final String? imageUrl;

  CartItemModel({
    required this.id,
    required this.productId,
    required this.productName,
    required this.farmerName,
    required this.price,
    required this.unit,
    required this.quantity,
    this.imageUrl,
  });

  double get subtotal => price * quantity;

  factory CartItemModel.fromJson(Map<String, dynamic> j) => CartItemModel(
        id: j['id'] ?? '',
        productId: j['product_id'] ?? '',
        productName: j['product_name'] ?? '',
        farmerName: j['farmer_name'] ?? '',
        price: (j['price'] ?? 0).toDouble(),
        unit: j['unit'] ?? 'kg',
        quantity: j['quantity'] ?? 1,
        imageUrl: j['image_url'],
      );

  static List<CartItemModel> mockList() => [
        CartItemModel(
          id: '1',
          productId: 'p1',
          productName: 'Carottes Bio',
          farmerName: 'Ferme Dar Benjelloun',
          price: 6.00,
          unit: 'kg',
          quantity: 2,
          imageUrl: null,
        ),
        CartItemModel(
          id: '2',
          productId: 'p2',
          productName: "Miel d'Argan",
          farmerName: 'Apiculteur Souss',
          price: 25.00,
          unit: 'unité',
          quantity: 1,
          imageUrl: null,
        ),
        CartItemModel(
          id: '3',
          productId: 'p3',
          productName: 'Fromage de Chèvre',
          farmerName: 'Coopérative Atlas',
          price: 8.00,
          unit: 'unité',
          quantity: 1,
          imageUrl: null,
        ),
      ];
}

// ─── CartModel ────────────────────────────────────────────────────────────────
class CartModel {
  final List<CartItemModel> items;
  final double deliveryFee;

  CartModel({required this.items, this.deliveryFee = 0});

  double get subtotal => items.fold(0, (sum, item) => sum + item.subtotal);
  double get total => subtotal + deliveryFee;
  int get itemCount => items.length;

  factory CartModel.fromJson(Map<String, dynamic> j) => CartModel(
        items: (j['items'] as List? ?? [])
            .map((e) => CartItemModel.fromJson(e))
            .toList(),
        deliveryFee: (j['delivery_fee'] ?? 0).toDouble(),
      );

  factory CartModel.mock() => CartModel(
        items: CartItemModel.mockList(),
        deliveryFee: 0,
      );
}