import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiClient {
  ApiClient._();
  static final ApiClient instance = ApiClient._();

  // TODO: replace with your backend base URL or make configurable
  final String baseUrl = 'https://api.example.com';

  Future<dynamic> get(String path) async {
    final uri = Uri.parse('$baseUrl$path');
    final res = await http.get(uri, headers: {'Accept': 'application/json'});
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return json.decode(res.body);
    }
    throw Exception('GET $path failed: ${res.statusCode}');
  }
}
