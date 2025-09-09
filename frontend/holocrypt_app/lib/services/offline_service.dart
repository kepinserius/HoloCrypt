import '../models/message.dart';
import '../models/marker.dart';
import 'api_service.dart';
import 'local_storage_service.dart';

class OfflineService {
  final ApiService _apiService;
  final LocalStorageService _localStorageService;
  
  OfflineService(this._apiService, this._localStorageService);
  
  // Get a message, first trying local storage, then API
  Future<Message?> getMessage(String messageId, {bool useCache = true}) async {
    // Try to get from local storage first if cache is enabled
    if (useCache) {
      final cachedMessage = await _localStorageService.getMessage(messageId);
      if (cachedMessage != null) {
        return Message.fromJson(cachedMessage);
      }
    }
    
    // If not in cache or cache is disabled, fetch from API
    try {
      final apiMessage = await _apiService.getMessage(messageId);
      if (apiMessage != null) {
        // Cache the message for offline use
        await _localStorageService.saveMessage(messageId, apiMessage);
        return Message.fromJson(apiMessage);
      }
    } catch (e) {
      // If API fails and we're in offline mode, we might still want to check cache
      if (useCache) {
        final cachedMessage = await _localStorageService.getMessage(messageId);
        if (cachedMessage != null) {
          return Message.fromJson(cachedMessage);
        }
      }
      // Re-throw the error if we can't get the message
      rethrow;
    }
    
    return null;
  }
  
  // Get a marker, first trying local storage, then API
  Future<Marker?> getMarker(String markerId, {bool useCache = true}) async {
    // Try to get from local storage first if cache is enabled
    if (useCache) {
      final cachedMarker = await _localStorageService.getMarker(markerId);
      if (cachedMarker != null) {
        return Marker.fromJson(cachedMarker);
      }
    }
    
    // If not in cache or cache is disabled, fetch from API
    try {
      final apiMarker = await _apiService.getMarker(markerId);
      if (apiMarker != null) {
        // Cache the marker for offline use
        await _localStorageService.saveMarker(markerId, apiMarker);
        return Marker.fromJson(apiMarker);
      }
    } catch (e) {
      // If API fails and we're in offline mode, we might still want to check cache
      if (useCache) {
        final cachedMarker = await _localStorageService.getMarker(markerId);
        if (cachedMarker != null) {
          return Marker.fromJson(cachedMarker);
        }
      }
      // Re-throw the error if we can't get the marker
      rethrow;
    }
    
    return null;
  }
  
  // Pre-cache messages for offline use
  Future<void> cacheMessages(List<String> messageIds) async {
    for (final messageId in messageIds) {
      try {
        final message = await _apiService.getMessage(messageId);
        if (message != null) {
          await _localStorageService.saveMessage(messageId, message);
        }
      } catch (e) {
        // Log error but continue with other messages
        print('Failed to cache message $messageId: $e');
      }
    }
  }
  
  // Pre-cache markers for offline use
  Future<void> cacheMarkers(List<String> markerIds) async {
    for (final markerId in markerIds) {
      try {
        final marker = await _apiService.getMarker(markerId);
        if (marker != null) {
          await _localStorageService.saveMarker(markerId, marker);
        }
      } catch (e) {
        // Log error but continue with other markers
        print('Failed to cache marker $markerId: $e');
      }
    }
  }
  
  // Check if we're in offline mode
  Future<bool> isOffline() async {
    try {
      // Try to make a simple API call to check connectivity
      // In a real implementation, we might want a dedicated endpoint for this
      await _apiService.getMessage("test");
      return false;
    } catch (e) {
      return true;
    }
  }
}