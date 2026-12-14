import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants.dart';

class Api {
  static Uri _u(String path) => Uri.parse('${AppConfig.apiBase}$path');

  static Future<Map<String, dynamic>> post(String path, Map<String, dynamic> body, {String? token}) async {
    final res = await http.post(_u(path),
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );
    final data = res.body.isEmpty ? <String, dynamic>{} : jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode >= 400 || data['ok'] == false) {
      throw ApiException(data['error']?.toString() ?? 'Request failed', code: data['code']?.toString(), status: res.statusCode);
    }
    return data;
  }
}

class ApiException implements Exception {
  final String message;
  final String? code;
  final int status;
  ApiException(this.message, {this.code, this.status = 500});
  @override
  String toString() => message;
}
