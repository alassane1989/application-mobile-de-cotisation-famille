import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';

class ApiService {
  static String? _token;
  
  static void setToken(String token) {
    _token = token;
  }
  
  static void clearToken() {
    _token = null;
  }
  
  static Map<String, String> _getHeaders() {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (_token != null) 'Authorization': 'Bearer $_token',
    };
  }
  
  static Future<Map<String, dynamic>> _handleResponse(http.Response response) async {
    final body = jsonDecode(response.body);
    
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    } else {
      throw Exception(body['message'] ?? 'Une erreur est survenue');
    }
  }
  
  // ========== AUTH ==========
  static Future<Map<String, dynamic>> register(Map<String, dynamic> data) async {
    print('--- API: register ---');
    print('URL: ${AppConstants.baseUrl}/register');
    
    final response = await http.post(
      Uri.parse('${AppConstants.baseUrl}/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );
    
    print('Status code: ${response.statusCode}');
    print('Response: ${response.body}');
    
    final result = await _handleResponse(response);
    if (result.containsKey('token')) {
      _token = result['token'];
    }
    return result;
  }
  
  static Future<Map<String, dynamic>> joinGroup(Map<String, dynamic> data) async {
    print('--- API: joinGroup ---');
    print('URL: ${AppConstants.baseUrl}/register/join');
    
    final response = await http.post(
      Uri.parse('${AppConstants.baseUrl}/register/join'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );
    
    print('Status code: ${response.statusCode}');
    print('Response: ${response.body}');
    
    final result = await _handleResponse(response);
    if (result.containsKey('token')) {
      _token = result['token'];
    }
    return result;
  }
  
  static Future<Map<String, dynamic>> login(String phone, String password) async {
    print('--- API Service: login ---');
    print('URL: ${AppConstants.baseUrl}/login');
    print('Phone: $phone');
    
    try {
      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'phone': phone, 'password': password}),
      );
      
      print('Status code: ${response.statusCode}');
      print('Response body: ${response.body}');
      
      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (result.containsKey('token')) {
          _token = result['token'];
          print('Token reçu: ${_token?.substring(0, 20)}...');
        }
        return result;
      } else {
        print('Erreur: status code ${response.statusCode}');
        throw Exception(jsonDecode(response.body)['message'] ?? 'Téléphone ou mot de passe incorrect');
      }
    } catch (e) {
      print('Exception: $e');
      rethrow;
    }
  }
  
  static Future<void> logout() async {
    if (_token != null) {
      await http.post(
        Uri.parse('${AppConstants.baseUrl}/logout'),
        headers: _getHeaders(),
      );
    }
    _token = null;
  }
  
  static Future<Map<String, dynamic>> getMe() async {
    final response = await http.get(
      Uri.parse('${AppConstants.baseUrl}/me'),
      headers: _getHeaders(),
    );
    return await _handleResponse(response);
  }
  
  static Future<Map<String, dynamic>> updateMobileNumbers({
    String? floozNumber,
    String? tmoneyNumber,
  }) async {
    final response = await http.put(
      Uri.parse('${AppConstants.baseUrl}/me/mobile-numbers'),
      headers: _getHeaders(),
      body: jsonEncode({
        if (floozNumber != null) 'flooz_number': floozNumber,
        if (tmoneyNumber != null) 'tmoney_number': tmoneyNumber,
      }),
    );
    return await _handleResponse(response);
  }
  
  // ========== DASHBOARD ==========
  static Future<Map<String, dynamic>> getDashboard() async {
    final response = await http.get(
      Uri.parse('${AppConstants.baseUrl}/dashboard'),
      headers: _getHeaders(),
    );
    return await _handleResponse(response);
  }
  
  // ========== GROUPES ==========
  static Future<Map<String, dynamic>> getGroupMembers(int groupId) async {
    final response = await http.get(
      Uri.parse('${AppConstants.baseUrl}/group/$groupId/members'),
      headers: _getHeaders(),
    );
    return await _handleResponse(response);
  }
  
  static Future<Map<String, dynamic>> generateInvitation(int groupId) async {
    final response = await http.post(
      Uri.parse('${AppConstants.baseUrl}/group/$groupId/invite'),
      headers: _getHeaders(),
    );
    return await _handleResponse(response);
  }
  
  // ========== MESSAGES ==========
  static Future<Map<String, dynamic>> sendMessage(int groupId, String content) async {
    final response = await http.post(
      Uri.parse('${AppConstants.baseUrl}/groups/$groupId/messages'),
      headers: _getHeaders(),
      body: jsonEncode({'content': content}),
    );
    return await _handleResponse(response);
  }
  
  static Future<Map<String, dynamic>> getMessages(int groupId) async {
    final response = await http.get(
      Uri.parse('${AppConstants.baseUrl}/groups/$groupId/messages'),
      headers: _getHeaders(),
    );
    return await _handleResponse(response);
  }
  
  // ========== ANNONCES ==========
  static Future<Map<String, dynamic>> createAnnouncement(
    int groupId,
    String title,
    String content,
    String type,
    bool isPinned,
  ) async {
    final response = await http.post(
      Uri.parse('${AppConstants.baseUrl}/groups/$groupId/announcements'),
      headers: _getHeaders(),
      body: jsonEncode({
        'title': title,
        'content': content,
        'type': type,
        'is_pinned': isPinned,
      }),
    );
    return await _handleResponse(response);
  }
  
  static Future<Map<String, dynamic>> getAnnouncements(int groupId) async {
    final response = await http.get(
      Uri.parse('${AppConstants.baseUrl}/groups/$groupId/announcements'),
      headers: _getHeaders(),
    );
    return await _handleResponse(response);
  }
  
  static Future<Map<String, dynamic>> addReaction(int announcementId, String reaction) async {
    final response = await http.post(
      Uri.parse('${AppConstants.baseUrl}/announcements/$announcementId/reaction'),
      headers: _getHeaders(),
      body: jsonEncode({'reaction': reaction}),
    );
    return await _handleResponse(response);
  }
  
  static Future<Map<String, dynamic>> removeReaction(int announcementId) async {
    final response = await http.delete(
      Uri.parse('${AppConstants.baseUrl}/announcements/$announcementId/reaction'),
      headers: _getHeaders(),
    );
    return await _handleResponse(response);
  }
  
  // ========== PAIEMENTS ==========
  static Future<Map<String, dynamic>> createPayment(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('${AppConstants.baseUrl}/payments'),
      headers: _getHeaders(),
      body: jsonEncode(data),
    );
    return await _handleResponse(response);
  }
  
  static Future<Map<String, dynamic>> getHistory() async {
    final response = await http.get(
      Uri.parse('${AppConstants.baseUrl}/history'),
      headers: _getHeaders(),
    );
    return await _handleResponse(response);
  }
  
  static Future<Map<String, dynamic>> getPendingPayments() async {
    final response = await http.get(
      Uri.parse('${AppConstants.baseUrl}/payments/pending'),
      headers: _getHeaders(),
    );
    return await _handleResponse(response);
  }
  
  static Future<Map<String, dynamic>> confirmPayment(int paymentId) async {
    final response = await http.put(
      Uri.parse('${AppConstants.baseUrl}/payments/$paymentId/confirm'),
      headers: _getHeaders(),
    );
    return await _handleResponse(response);
  }
}