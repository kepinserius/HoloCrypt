import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static const String _messagesKey = 'cached_messages';
  static const String _markersKey = 'cached_markers';
  
  // Save a message to local storage
  Future<void> saveMessage(String messageId, Map<String, dynamic> message) async {
    final prefs = await SharedPreferences.getInstance();
    
    // Get existing messages
    final existingMessages = await getMessages();
    
    // Add or update the message
    existingMessages[messageId] = message;
    
    // Save back to storage
    await prefs.setString(_messagesKey, jsonEncode(existingMessages));
  }
  
  // Get a message from local storage
  Future<Map<String, dynamic>?> getMessage(String messageId) async {
    final prefs = await SharedPreferences.getInstance();
    final messagesString = prefs.getString(_messagesKey);
    
    if (messagesString == null) {
      return null;
    }
    
    final messages = jsonDecode(messagesString);
    return messages[messageId];
  }
  
  // Get all cached messages
  Future<Map<String, dynamic>> getMessages() async {
    final prefs = await SharedPreferences.getInstance();
    final messagesString = prefs.getString(_messagesKey);
    
    if (messagesString == null) {
      return {};
    }
    
    return Map<String, dynamic>.from(jsonDecode(messagesString));
  }
  
  // Save a marker to local storage
  Future<void> saveMarker(String markerId, Map<String, dynamic> marker) async {
    final prefs = await SharedPreferences.getInstance();
    
    // Get existing markers
    final existingMarkers = await getMarkers();
    
    // Add or update the marker
    existingMarkers[markerId] = marker;
    
    // Save back to storage
    await prefs.setString(_markersKey, jsonEncode(existingMarkers));
  }
  
  // Get a marker from local storage
  Future<Map<String, dynamic>?> getMarker(String markerId) async {
    final prefs = await SharedPreferences.getInstance();
    final markersString = prefs.getString(_markersKey);
    
    if (markersString == null) {
      return null;
    }
    
    final markers = jsonDecode(markersString);
    return markers[markerId];
  }
  
  // Get all cached markers
  Future<Map<String, dynamic>> getMarkers() async {
    final prefs = await SharedPreferences.getInstance();
    final markersString = prefs.getString(_markersKey);
    
    if (markersString == null) {
      return {};
    }
    
    return Map<String, dynamic>.from(jsonDecode(markersString));
  }
  
  // Clear all cached data
  Future<void> clearCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_messagesKey);
    await prefs.remove(_markersKey);
  }
}