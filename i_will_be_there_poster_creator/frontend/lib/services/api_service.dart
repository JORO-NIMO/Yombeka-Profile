import 'dart:convert';
import 'package:http/http.dart' as http;

// Simple API client to talk to backend. For MVP the server base URL is configurable.
const _defaultBaseUrl = 'http://localhost:4000';
const _prodBaseUrl = String.fromEnvironment('PROD_BASE_URL', defaultValue: _defaultBaseUrl);

class ApiService {
  final String baseUrl;
  ApiService({this.baseUrl = _prodBaseUrl});

  Future<Map<String, dynamic>?> login(String email, String password) async {
    final res = await http.post(Uri.parse('$baseUrl/login'), body: jsonEncode({'email': email, 'password': password}), headers: {'Content-Type': 'application/json'});
    if (res.statusCode == 200) return jsonDecode(res.body) as Map<String, dynamic>;
    return {'message': 'Failed (${res.statusCode})'};
  }

  Future<Map<String, dynamic>?> register(String email, String password) async {
    final res = await http.post(Uri.parse('$baseUrl/register'), body: jsonEncode({'email': email, 'password': password}), headers: {'Content-Type': 'application/json'});
    if (res.statusCode == 201) return jsonDecode(res.body) as Map<String, dynamic>;
    return {'message': 'Failed (${res.statusCode})'};
  }

  Future<Map<String, dynamic>?> createEvent(String token, Map<String, dynamic> payload) async {
    final res = await http.post(Uri.parse('$baseUrl/events'), body: jsonEncode(payload), headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'});
    if (res.statusCode == 201) return jsonDecode(res.body) as Map<String, dynamic>;
    return null;
  }

  Future<Map<String, dynamic>?> uploadFile(String token, String fieldName, List<int> bytes, String filename) async {
    // Multipart upload for image/logo
    final uri = Uri.parse('$baseUrl/events/upload');
    final request = http.MultipartRequest('POST', uri);
    request.headers['Authorization'] = 'Bearer $token';
    request.files.add(http.MultipartFile.fromBytes(fieldName, bytes, filename: filename));
    final streamed = await request.send();
    final res = await http.Response.fromStream(streamed);
    if (res.statusCode == 200) return jsonDecode(res.body) as Map<String, dynamic>;
    return null;
  }

  Future<Map<String, dynamic>?> saveTemplate(String token, Map<String, dynamic> payload) async {
    // For MVP we reuse events endpoint for saving poster templates by creating an event with a template flag
    final res = await http.post(Uri.parse('$baseUrl/events'), body: jsonEncode(payload), headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'});
    if (res.statusCode == 201) return jsonDecode(res.body) as Map<String, dynamic>;
    return null;
  }

  Future<Map<String, dynamic>?> getEvent(String id) async {
    final res = await http.get(Uri.parse('$baseUrl/events/$id'));
    if (res.statusCode == 200) return jsonDecode(res.body) as Map<String, dynamic>;
    return null;
  }
}
