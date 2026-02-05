import 'package:dio/dio.dart';

class ApiService {
  final Dio _dio = Dio();

  Future<Map<String, dynamic>> sendMessage(String msg) async {
    final response = await _dio.post(
      "http://10.0.2.2:8000/chat",
      data: {"message": msg},
    );
    return response.data;
  }
}
