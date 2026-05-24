import '../api/api_client.dart';
import '../models/cart_summary.dart';

class SampleRepository {
  final ApiClient api;

  SampleRepository({ApiClient? api}) : api = api ?? ApiClient.instance;

  Future<CartSummary> fetchCartSummary() async {
    final data = await api.get('/cart/summary');
    if (data is Map<String, dynamic>) {
      return CartSummary.fromJson(data);
    }
    // fallback if API returns a nested payload
    return CartSummary.fromJson((data as Map).cast<String, dynamic>());
  }
}
