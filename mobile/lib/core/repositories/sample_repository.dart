import '../models/cart_summary.dart';
import '../../features/client/dto/panier_dto.dart';
import '../../features/client/services/api_client.dart';

class SampleRepository {
  SampleRepository();

  Future<CartSummary> fetchCartSummary() async {
    final response = await ApiClient.instance.get('/api/v1/client/panier');
    final panier = PanierResponseDTO.fromJson(response.data);
    return CartSummary(count: panier.lignes.length);
  }
}
