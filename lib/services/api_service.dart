//import 'package:dio/dio.dart';
import 'package:dio/dio.dart';

import '../utils/constants.dart';

class ApiService {
  late Dio _dio;

  ApiService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Add interceptors for logging
    _dio.interceptors.add(
      LogInterceptor(
        request: true,
        requestBody: true,
        responseBody: true,
        error: true,
      ),
    );
  }

  // Set authorization token
  void setAuthToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  // Generic GET request
  Future<Response> get(String endpoint, {Map<String, dynamic>? queryParams}) async {
    try {
      return await _dio.get(endpoint, queryParameters: queryParams);
    } catch (e) {
      rethrow;
    }
  }

  // Generic POST request
  Future<Response> post(String endpoint, {dynamic data}) async {
    try {
      return await _dio.post(endpoint, data: data);
    } catch (e) {
      rethrow;
    }
  }

  // Upload image for crop diagnosis
  Future<Response> uploadImage(String imagePath) async {
    try {
      FormData formData = FormData.fromMap({
        'image': await MultipartFile.fromFile(imagePath),
      });
      return await _dio.post(AppConstants.cropDiagnosisEndpoint, data: formData);
    } catch (e) {
      rethrow;
    }
  }

  // Fetch market prices
  Future<Response> getMarketPrices({String? district}) async {
    try {
      return await get(
        AppConstants.marketPricesEndpoint,
        queryParams: district != null ? {'district': district} : null,
      );
    } catch (e) {
      rethrow;
    }
  }

  // Fetch schemes
  Future<Response> getSchemes({String? language}) async {
    try {
      return await get(
        AppConstants.schemesEndpoint,
        queryParams: language != null ? {'language': language} : null,
      );
    } catch (e) {
      rethrow;
    }
  }

  // Chat with AI
  Future<Response> sendChatMessage(String message) async {
    try {
      return await post(
        AppConstants.chatEndpoint,
        data: {'message': message},
      );
    } catch (e) {
      rethrow;
    }
  }
}