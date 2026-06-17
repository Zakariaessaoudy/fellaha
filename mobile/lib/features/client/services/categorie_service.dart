import 'api_client.dart';
import '../../../core/utils/json_utils.dart';

class CategorieDTO {
  final int id;
  final String nom;
  final String? icone;

  CategorieDTO({required this.id, required this.nom, this.icone});

  factory CategorieDTO.fromJson(Map<String, dynamic> json) => CategorieDTO(
    id: parseInt(json['id']),
    nom: json['nom'] ?? json['name'] ?? '',
    icone: json['icone'] ?? json['icon'],
  );
}

class CategorieService {
  static Future<List<CategorieDTO>> listerToutes() async {
    final r = await ApiClient.instance.get('/api/v1/categories');
    final items = r.data is List ? r.data : listFromPage(r.data);
    return items
        .whereType<Map<String, dynamic>>()
        .map((j) => CategorieDTO.fromJson(j))
        .toList();
  }
}
