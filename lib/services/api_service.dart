import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:kiit_quest/models.dart';

class ApiService {
  static const String API_BASE_URL = 'https://kiit-quest-backend.vercel.app/api';
  final String _baseUrl = API_BASE_URL;
  final http.Client client;
  final _storage = const FlutterSecureStorage();
  final String _kTokenKey = 'jwt_token';
  final String _kRoleKey = 'user_role';

  ApiService({http.Client? client}) : client = client ?? http.Client();

  String _cleanSemester(String semester) {
    String cleaned = semester.replaceAll(RegExp(r'[^0-9]'), '');
    return cleaned.isEmpty ? semester : cleaned;
  }

  String _parseError(http.Response response) {
    print("DEBUG: Raw Server Body: ${response.body}");
    try {
      final errorBody = jsonDecode(response.body);
      return errorBody['message']?.toString() ?? 'Error: ${response.statusCode}';
    } catch (e) {
      return 'Request failed: ${response.statusCode}';
    }
  }

 
  Future<void> storeToken(String token) async => await _storage.write(key: _kTokenKey, value: token);
  Future<String?> getToken() async => await _storage.read(key: _kTokenKey);
  Future<void> deleteToken() async => await _storage.delete(key: _kTokenKey);
  Future<void> storeRole(String role) async => await _storage.write(key: _kRoleKey, value: role);
  Future<String?> getRole() async => await _storage.read(key: _kRoleKey);
  Future<void> deleteRole() async => await _storage.delete(key: _kRoleKey);

  Future<Map<String, dynamic>> loginUser(String email, String password) async {
    final response = await client.post(
      Uri.parse('$_baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final token = data['token'];
      if (token is String) {
        await storeToken(token);
        if (data['role'] is String) await storeRole(data['role']);
        return data;
      }
      throw Exception('Invalid token received');
    } else {
      throw Exception(_parseError(response));
    }
  }

  Future<void> signupUser({
    required String name,
    required String email,
    required String password,
    required String school,
    required String branch,
    required String semester,
    required String phone,
  }) async {
    final response = await client.post(
      Uri.parse('$_baseUrl/auth/signup'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
        'school': school,
        'branch': branch,
        'semester': _cleanSemester(semester),
        'phone': phone,
      }),
    );

    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      final token = data['token'];
      if (token is String) {
        await storeToken(token);
        return;
      }
      throw Exception('Invalid token received');
    } else {
      throw Exception(_parseError(response));
    }
  }


  Future<void> requestPasswordResetOTP(String email) async {
    final response = await client.post(
      Uri.parse('$_baseUrl/auth/forgot-password'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email}),
    );

    if (response.statusCode != 200) {
      throw Exception(_parseError(response));
    }
  }

  Future<void> resetPasswordWithOTP({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    final response = await client.post(
      Uri.parse('$_baseUrl/auth/reset-password'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'otp': otp,
        'newPassword': newPassword,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception(_parseError(response));
    }
  }

  Future<Map<String, dynamic>> fetchUserProfile() async {
    final token = await getToken();
    if (token == null) throw Exception('Not authenticated');
    final response = await client.get(Uri.parse('$_baseUrl/user/profile'), headers: {'Authorization': 'Bearer $token'});
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception(_parseError(response));
  }

  Future<void> updateUserProfile(User user) async {
    final token = await getToken();
    final response = await client.put(Uri.parse('$_baseUrl/user/profile'), headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'}, body: jsonEncode(user.toJson()));
    if (response.statusCode != 200) throw Exception(_parseError(response));
  }

  Future<void> deleteUserProfile() async {
    final token = await getToken();
    if (token == null) throw Exception('Not authenticated');

    final response = await client.delete(
      Uri.parse('$_baseUrl/user/profile'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode != 200) {
      throw Exception(_parseError(response));
    }
  }


  Future<List<Subject>> fetchSubjects({
    required String school,
    required String branch,
    required String semester,
  }) async {
    final token = await getToken();
    if (token == null) throw Exception('Not authenticated');

    final uri = Uri.parse('$_baseUrl/pyq/subjects').replace(queryParameters: {
      'school': school.trim(),
      'branch': branch.trim(),
      'semester': _cleanSemester(semester),
    });

    final response = await client.get(uri, headers: {'Authorization': 'Bearer $token'});

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Subject.fromJson(json)).toList();
    } else {
      throw Exception(_parseError(response));
    }
  }

  Future<List<String>> fetchYears({
    required String subjectId,
    String? type,
  }) async {
    final token = await getToken();
    if (token == null) throw Exception('Not authenticated');

    final Map<String, String> queryParams = {'subjectId': subjectId};
    if (type != null) {
      queryParams['type'] = type;
    }

    final uri = Uri.parse('$_baseUrl/pyq/years').replace(
      queryParameters: queryParams,
    );

    final response = await client.get(uri, headers: {'Authorization': 'Bearer $token'});

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((year) => year.toString()).toList();
    } else {
      throw Exception(_parseError(response));
    }
  }

  Future<String> fetchFileUrl({
    required String subjectId,
    required String year,
    required String type,
  }) async {
    final token = await getToken();
    if (token == null) throw Exception('Not authenticated');

    final uri = Uri.parse('$_baseUrl/pyq/file-url').replace(
      queryParameters: {
        'subjectId': subjectId.trim(),
        'year': year.trim(),
        'type': type.trim(),
      },
    );

    final response = await client.get(
      uri,
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final String fileUrl = data['fileUrl'] ?? '';
      if (fileUrl.isEmpty) throw Exception('File URL is empty in response');
      return fileUrl; 
    } else {
      throw Exception(_parseError(response));
    }
  }

 
  Future<List<Subject>> fetchStudyMaterialSubjects({
    required String school,
    required String branch,
    required String semester,
  }) async {
    final token = await getToken();
    if (token == null) throw Exception('Not authenticated');

    final uri = Uri.parse('$_baseUrl/study-material/subjects').replace(queryParameters: {
      'school': school.trim(),
      'branch': branch.trim(),
      'semester': _cleanSemester(semester),
    });

    final response = await client.get(uri, headers: {'Authorization': 'Bearer $token'});

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Subject.fromJson(json)).toList();
    } else {
      throw Exception(_parseError(response));
    }
  }

  Future<List<StudyMaterial>> fetchStudyFiles(String subjectId) async {
    final token = await getToken();
    if (token == null) throw Exception('Not authenticated');

    final uri = Uri.parse('$_baseUrl/study-material/files').replace(queryParameters: {
      'subjectId': subjectId.trim(),
    });

    final response = await client.get(uri, headers: {'Authorization': 'Bearer $token'});

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => StudyMaterial.fromJson(json)).toList();
    } else {
      throw Exception(_parseError(response));
    }
  }

  String getProxiedPdfUrl(String driveUrl) {
    final encodedUrl = Uri.encodeComponent(driveUrl);
    return "$_baseUrl/pdf?url=$encodedUrl";
  }

 
  Future<List<CommunityPost>> fetchAllPosts() async {
    final token = await getToken();
    if (token == null) throw Exception('Not authenticated');
    final response = await client.get(Uri.parse('$_baseUrl/posts/all'), headers: {'Authorization': 'Bearer $token'});
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => CommunityPost.fromJson(json)).toList();
    }
    throw Exception(_parseError(response));
  }

  Future<Map<String, dynamic>> togglePostLike(String postId) async {
    final token = await getToken();
    if (token == null) throw Exception('Not authenticated');
    final response = await client.put(Uri.parse('$_baseUrl/posts/$postId/like'), headers: {'Authorization': 'Bearer $token'});
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception(_parseError(response));
  }

  Future<void> createPost(String content) async {
    final token = await getToken();
    if (token == null) throw Exception('Not authenticated');
    final response = await client.post(Uri.parse('$_baseUrl/posts/create'), headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'}, body: jsonEncode({'content': content}));
    if (response.statusCode != 201) throw Exception(_parseError(response));
  }

  Future<void> logoutUser() async {
    await deleteToken();
    await deleteRole();
  }
}