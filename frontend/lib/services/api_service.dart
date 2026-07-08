import 'package:dio/dio.dart';

import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

String get _backendUrl {
  if (kIsWeb) {
    // Check if we are running in release mode (production on Vercel)
    if (const bool.fromEnvironment('dart.vm.product')) {
      return '/api';
    }
    return 'http://localhost:8000';
  } else if (Platform.isAndroid) {
    return 'http://10.0.2.2:8000';
  } else {
    return 'http://localhost:8000';
  }
}

class ApiService {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: _backendUrl,
    connectTimeout: const Duration(seconds: 60),
    receiveTimeout: const Duration(seconds: 120),
  ));

  Future<Map<String, dynamic>> askCopilot(String query, List<Map<String, String>> chatHistory) async {
    try {
      final response = await _dio.post('/copilot', data: {
        'query': query,
        'chat_history': chatHistory
      });
      if (response.data != null && response.data['status'] == 'success') {
        return response.data['response'];
      } else {
        throw Exception(response.data?['message'] ?? 'Unknown error');
      }
    } catch (e) {
      throw Exception('Failed to communicate with Copilot: $e');
    }
  }

  Future<List<dynamic>> getAssets() async {
    try {
      final response = await _dio.get('/assets');
      return response.data;
    } catch (e) {
      throw Exception('Failed to get assets: $e');
    }
  }
}

final apiService = ApiService();
