import 'package:dio/dio.dart';

import '../auth/auth_session.dart';
import '../config/app_config.dart';

class ApiClient {
  ApiClient._();

  static final ApiClient instance = ApiClient._();

  late AuthSession _session;
  late final Dio dio =
      Dio(
          BaseOptions(
            baseUrl: AppConfig.apiBaseUrl,
            connectTimeout: const Duration(seconds: 12),
            receiveTimeout: const Duration(seconds: 20),
            headers: const {'Accept': 'application/json'},
          ),
        )
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              final token = _session.token;
              if (token != null && token.isNotEmpty) {
                options.headers['Authorization'] = 'Bearer $token';
              }
              handler.next(options);
            },
          ),
        );

  void attachSession(AuthSession session) {
    _session = session;
  }

  String errorMessage(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map) {
        return '${data['message'] ?? data['error'] ?? data['detail'] ?? 'Erreur backend'}';
      }
      if (data is String && data.trim().isNotEmpty) return data;
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout) {
        return 'Le backend ne répond pas. Vérifiez le WiFi et API_BASE_URL.';
      }
      return error.message ?? 'Erreur réseau';
    }
    return error.toString().replaceFirst('Exception: ', '');
  }
}
