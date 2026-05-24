import '../models/model.dart';

abstract class ApiService {
  static late ApiService instance;

  Future<DashboardStats> fetchDashboardStats();
  Future<List<OrderModel>> fetchOrders();
  Future<List<ProductModel>> fetchMyProducts();
  Future<CartModel> fetchCart();
}
