import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:chat_app/config/app_config.dart';

class ApiService {
  String? _token;

  void setToken(String token) {
    _token = token;
  }

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  Future<Map<String, dynamic>> register(
      String name, String email, String password) async {
    final response = await http.post(
      Uri.parse('${AppConfig.apiUrl}${AppConfig.registerEndpoint}'),
      headers: _headers,
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    );
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('${AppConfig.apiUrl}${AppConfig.loginEndpoint}'),
      headers: _headers,
      body: jsonEncode({'email': email, 'password': password}),
    );
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getProfile() async {
    final response = await http.get(
      Uri.parse('${AppConfig.apiUrl}${AppConfig.profileEndpoint}'),
      headers: _headers,
    );
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<List<dynamic>> getUsers() async {
    final response = await http.get(
      Uri.parse('${AppConfig.apiUrl}${AppConfig.usersEndpoint}'),
      headers: _headers,
    );
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return data['users'] as List<dynamic>;
  }

  Future<Map<String, dynamic>> getUserById(String userId) async {
    final response = await http.get(
      Uri.parse('${AppConfig.apiUrl}${AppConfig.usersEndpoint}/$userId'),
      headers: _headers,
    );
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> updateProfile(String name,
      {File? imageFile}) async {
    final request = http.MultipartRequest(
      'PUT',
      Uri.parse('${AppConfig.apiUrl}${AppConfig.usersEndpoint}/profile'),
    );
    request.headers['Authorization'] = 'Bearer $_token';
    request.fields['name'] = name;

    if (imageFile != null) {
      request.files.add(
        await http.MultipartFile.fromPath('profileImage', imageFile.path),
      );
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<List<dynamic>> getMessages(String userId) async {
    final response = await http.get(
      Uri.parse('${AppConfig.apiUrl}${AppConfig.messagesEndpoint}/$userId'),
      headers: _headers,
    );
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return data['messages'] as List<dynamic>;
  }

  Future<List<dynamic>> getConversations() async {
    final response = await http.get(
      Uri.parse('${AppConfig.apiUrl}${AppConfig.conversationsEndpoint}'),
      headers: _headers,
    );
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return data['conversations'] as List<dynamic>;
  }

  Future<Map<String, dynamic>> sendMessage(
      String receiverId, String message, String type) async {
    final response = await http.post(
      Uri.parse('${AppConfig.apiUrl}${AppConfig.messagesEndpoint}'),
      headers: _headers,
      body: jsonEncode({
        'receiverId': receiverId,
        'message': message,
        'type': type,
      }),
    );
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<void> markAsSeen(String senderId) async {
    await http.put(
      Uri.parse(
          '${AppConfig.apiUrl}${AppConfig.messagesEndpoint}/seen/$senderId'),
      headers: _headers,
    );
  }
}
