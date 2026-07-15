import 'package:dio/dio.dart';

class LlmClient {
  final Dio _dio;

  LlmClient() : _dio = Dio(BaseOptions(
    baseUrl: 'https://api.proxy-dailynote.com',
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ));

  Future<Response> post(String path, {dynamic data}) async {
    return await _dio.post(path, data: data);
  }
}