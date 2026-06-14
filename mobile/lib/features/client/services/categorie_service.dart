import 'api_client.dart';

class CategorieDTO {
  final int id;
  final String nom;
  final String? icone;

  CategorieDTO({required this.id, required this.nom, this.icone});

  factory CategorieDTO.fromJson(Map<String, dynamic> json) => CategorieDTO(
    id: json['id'],
    nom: json['nom'],
    icone: json['icone'],
  );
}

class CategorieService {
  static Future<List<CategorieDTO>> listerToutes() async {
    final r = await ApiClient.instance.get('/api/v1/categories');
    return (r.data as List).map((j) => CategorieDTO.fromJson(j)).toList();
  }
}