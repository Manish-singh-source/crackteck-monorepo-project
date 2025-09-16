import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../core/constants.dart';

/// API Service for handling HTTP requests
class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  late final Dio _dio;

  void initialize() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: const Duration(seconds: AppConstants.apiTimeout),
        receiveTimeout: const Duration(seconds: AppConstants.apiTimeout),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Add interceptors for logging in debug mode
    if (kDebugMode) {
      _dio.interceptors.add(
        LogInterceptor(
          requestBody: true,
          responseBody: true,
          requestHeader: true,
          responseHeader: false,
        ),
      );
    }
  }

  /// Get SDUI JSON for a specific page
  Future<Map<String, dynamic>?> getSduiPage(
    String pageName, {
    String? role,
  }) async {
    try {
      String endpoint;
      Map<String, dynamic> queryParams = {};

      // Handle special cases for sales dashboard
      if (pageName == 'sales/dashboard') {
        endpoint = '/sales/dashboard/sdui';
        // Add role as query parameter for sales endpoints
        if (role != null) {
          queryParams['role'] = role;
        }
      } else {
        endpoint = '${AppConstants.sduiEndpoint}/$pageName';
      }

      debugPrint(
        'API Service: Fetching SDUI page: $pageName from endpoint: $endpoint with role: $role',
      );

      final response = await _dio.get(endpoint, queryParameters: queryParams);

      if (response.statusCode == 200) {
        debugPrint('API Service: Successfully loaded SDUI page: $pageName');
        return response.data as Map<String, dynamic>;
      }
      return null;
    } on DioException catch (e) {
      debugPrint('Error fetching SDUI page $pageName: ${e.message}');
      return null;
    } catch (e) {
      debugPrint('Unexpected error fetching SDUI page $pageName: $e');
      return null;
    }
  }

  /// Login with phone number
  Future<Map<String, dynamic>?> login({
    required String phoneNumber,
    required String role,
  }) async {
    try {
      final response = await _dio.post(
        '${AppConstants.authEndpoint}/login',
        data: {'phone_number': phoneNumber, 'role': role},
      );

      if (response.statusCode == 200) {
        return response.data as Map<String, dynamic>;
      }
      return null;
    } on DioException catch (e) {
      debugPrint('Error during login: ${e.message}');
      return null;
    } catch (e) {
      debugPrint('Unexpected error during login: $e');
      return null;
    }
  }

  /// Verify OTP
  Future<Map<String, dynamic>?> verifyOtp({
    required String phoneNumber,
    required String otp,
    required String role,
  }) async {
    try {
      final response = await _dio.post(
        '${AppConstants.authEndpoint}/verify-otp',
        data: {'phone_number': phoneNumber, 'otp': otp, 'role': role},
      );

      if (response.statusCode == 200) {
        return response.data as Map<String, dynamic>;
      }
      return null;
    } on DioException catch (e) {
      debugPrint('Error verifying OTP: ${e.message}');
      return null;
    } catch (e) {
      debugPrint('Unexpected error verifying OTP: $e');
      return null;
    }
  }

  /// Sign up new user
  Future<Map<String, dynamic>?> signUp({
    required String phoneNumber,
    required String name,
    required String role,
  }) async {
    try {
      final response = await _dio.post(
        '${AppConstants.authEndpoint}/signup',
        data: {'phone_number': phoneNumber, 'name': name, 'role': role},
      );

      if (response.statusCode == 201) {
        return response.data as Map<String, dynamic>;
      }
      return null;
    } on DioException catch (e) {
      debugPrint('Error during signup: ${e.message}');
      return null;
    } catch (e) {
      debugPrint('Unexpected error during signup: $e');
      return null;
    }
  }

  /// Generic GET request
  Future<Map<String, dynamic>?> get(String endpoint) async {
    try {
      final response = await _dio.get(endpoint);

      if (response.statusCode == 200) {
        return response.data as Map<String, dynamic>;
      }
      return null;
    } on DioException catch (e) {
      debugPrint('Error in GET request to $endpoint: ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('Unexpected error in GET request to $endpoint: $e');
      rethrow;
    }
  }

  /// Generic POST request
  Future<Map<String, dynamic>?> post(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    try {
      // Clean endpoint to avoid duplication
      String cleanEndpoint = endpoint;
      if (cleanEndpoint.startsWith('/api/v1/')) {
        cleanEndpoint = cleanEndpoint.substring(
          8,
        ); // Remove '/api/v1/' completely (8 characters)
      }

      debugPrint('Making POST request to $cleanEndpoint with data: $data');
      final response = await _dio.post(cleanEndpoint, data: data);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return response.data as Map<String, dynamic>;
      }
      return null;
    } on DioException catch (e) {
      debugPrint('Error in POST request to $endpoint: ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('Unexpected error in POST request to $endpoint: $e');
      rethrow;
    }
  }

  /// Set authorization token
  void setAuthToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  /// Clear authorization token
  void clearAuthToken() {
    _dio.options.headers.remove('Authorization');
  }
}
