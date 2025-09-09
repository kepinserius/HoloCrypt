import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:holocrypt_app/services/local_storage_service.dart';

void main() {
  group('LocalStorageService', () {
    late LocalStorageService localStorageService;

    setUp(() {
      TestWidgetsFlutterBinding.ensureInitialized();
      localStorageService = LocalStorageService();
    });

    test('saves and retrieves message', () async {
      // Mock shared preferences
      SharedPreferences.setMockInitialValues({});
      
      const messageId = 'message123';
      const messageData = {
        'id': 'message123',
        'content': 'Test message',
        'sender': 'user1',
        'recipient': 'user2',
        'timestamp': '2023-01-01T00:00:00Z',
        'marker_id': 'marker123',
        'is_encrypted': true,
      };
      
      await localStorageService.saveMessage(messageId, messageData);
      final retrievedMessage = await localStorageService.getMessage(messageId);
      
      expect(retrievedMessage, isNotNull);
      expect(retrievedMessage!['id'], equals(messageId));
      expect(retrievedMessage['content'], equals('Test message'));
    });

    test('saves and retrieves marker', () async {
      // Mock shared preferences
      SharedPreferences.setMockInitialValues({});
      
      const markerId = 'marker123';
      const markerData = {
        'id': 'marker123',
        'marker_type': 'qr',
        'data': 'marker_data',
        'created_at': '2023-01-01T00:00:00Z',
      };
      
      await localStorageService.saveMarker(markerId, markerData);
      final retrievedMarker = await localStorageService.getMarker(markerId);
      
      expect(retrievedMarker, isNotNull);
      expect(retrievedMarker!['id'], equals(markerId));
      expect(retrievedMarker['marker_type'], equals('qr'));
    });

    test('returns null for non-existent message', () async {
      // Mock shared preferences
      SharedPreferences.setMockInitialValues({});
      
      final result = await localStorageService.getMessage('nonexistent');
      expect(result, isNull);
    });

    test('returns null for non-existent marker', () async {
      // Mock shared preferences
      SharedPreferences.setMockInitialValues({});
      
      final result = await localStorageService.getMarker('nonexistent');
      expect(result, isNull);
    });

    test('handles empty data', () async {
      // Mock shared preferences
      SharedPreferences.setMockInitialValues({});
      
      await localStorageService.saveMessage('', {});
      final result = await localStorageService.getMessage('');
      expect(result, isNotNull);
    });
  });
}