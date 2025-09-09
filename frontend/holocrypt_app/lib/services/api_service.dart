import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  final String baseUrl;
  
  ApiService(this.baseUrl);
  
  // Register a new user
  Future<bool> register(String username, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username,
        'password': password,
      }),
    );
    
    return response.statusCode == 200;
  }
  
  // Login user
  Future<bool> login(String username, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username,
        'password': password,
      }),
    );
    
    return response.statusCode == 200;
  }
  
  // Create a new message
  Future<String?> createMessage(String content, String markerId, String encryptionKey) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/messages'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'content': content,
        'marker_id': markerId,
        'encryption_key': encryptionKey,
      }),
    );
    
    if (response.statusCode == 200) {
      // In a real implementation, we would parse the response to get the message ID
      return "message_12345";
    }
    
    return null;
  }
  
  // Get a message by ID
  Future<Map<String, dynamic>?> getMessage(String messageId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/messages/$messageId'),
    );
    
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    
    return null;
  }
  
  // Upload a marker
  Future<String?> uploadMarker(String markerType, String data) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/markers'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'marker_type': markerType,
        'data': data,
      }),
    );
    
    if (response.statusCode == 200) {
      // In a real implementation, we would parse the response to get the marker ID
      return "marker_12345";
    }
    
    return null;
  }
  
  // Get a marker by ID
  Future<Map<String, dynamic>?> getMarker(String markerId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/markers/$markerId'),
    );
    
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    
    return null;
  }
}