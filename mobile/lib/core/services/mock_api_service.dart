import '../models/model.dart';
import 'api_service.dart';

class MockApiService implements ApiService {
  @override
  Future<CartModel> fetchCart() async {
    await Future.delayed(const Duration(milliseconds: 450));
    return CartModel.mock();
  }

  @override
  Future<DashboardStats> fetchDashboardStats() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return DashboardStats.mock();
  }

  @override
  Future<List<OrderModel>> fetchOrders() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return OrderModel.mockList();
  }

  @override
  Future<List<ProductModel>> fetchMyProducts() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _mockProducts();
  }

  List<ProductModel> _mockProducts() => [
        ProductModel(
          id: '1',
          name: 'Tomates Rondes',
          category: 'Légumes',
          price: 4.50,
          unit: 'kg',
          quantity: 150,
          harvestDate: DateTime.now().subtract(const Duration(days: 2)),
          description: 'Tomates fraîches de qualité supérieure.',
          isActive: true,
        ),
        ProductModel(
          id: '2',
          name: "Miel d'Argan",
          category: 'Huiles',
          price: 120.00,
          unit: 'unité',
          quantity: 30,
          harvestDate: DateTime.now().subtract(const Duration(days: 10)),
          description: 'Miel naturel 100% pur.',
          isActive: true,
        ),
        ProductModel(
          id: '3',
          name: 'Carottes Bio',
          category: 'Légumes',
          price: 3.00,
          unit: 'kg',
          quantity: 80,
          harvestDate: DateTime.now().subtract(const Duration(days: 1)),
          description: 'Carottes biologiques cultivées sans pesticides.',
          isActive: false,
        ),
        ProductModel(
          id: '4',
          name: 'Blé Dur',
          category: 'Céréales',
          price: 2.20,
          unit: 'kg',
          quantity: 500,
          harvestDate: DateTime.now().subtract(const Duration(days: 30)),
          description: 'Blé dur de qualité mouture.',
          isActive: true,
        ),
        ProductModel(
          id: '5',
          name: 'Fromage de Chèvre',
          category: 'Produits laitiers',
          price: 35.00,
          unit: 'unité',
          quantity: 20,
          harvestDate: DateTime.now().subtract(const Duration(days: 3)),
          description: 'Fromage artisanal de chèvre.',
          isActive: true,
        ),
      ];
}
