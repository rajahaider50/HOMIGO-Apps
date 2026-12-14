import 'api.dart';

class OtpService {
  static Future<Map<String, dynamic>> send({required String phone, required String role}) {
    return Api.post('/api/otp/send', {'phone': phone, 'role': role});
  }

  static Future<Map<String, dynamic>> verify({required String phone, required String otp, required String role}) {
    return Api.post('/api/otp/verify', {'phone': phone, 'otp': otp, 'role': role});
  }
}
