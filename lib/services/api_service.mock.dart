import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kiit_quest/services/api_service.dart';

class MockApiService {
  static ApiService create() {
    final client = MockClient((request) async {
      if (request.url.toString().endsWith('/auth/register')) {
        return http.Response(json.encode({'token': 'mock_token'}), 201);
      }
      return http.Response('Not Found', 404);
    });
    return ApiService(client: client);
  }
}
