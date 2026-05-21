import 'package:dio/dio.dart';

import '../services/api_client.dart';


class AvisService {
  static final Dio _dio = ApiClient.instance;

  // ✅ Note moyenne d'un fellah
  static Future<double?> getNoteMoyenneFellah(int fellahId) async {
    try {
      final response = await _dio.get(
        '/api/v1/avis/fellah/$fellahId/moyenne',
      );
      return (response.data['moyenne'] as num?)?.toDouble();
    } on DioException catch (_) {
      return null; // pas d'avis = null, pas de crash
    }
  }
}