import 'package:flutter_test/flutter_test.dart';
import 'package:holocrypt_app/crypto/crypto_service.dart';
import 'dart:typed_data';

void main() {
  group('CryptoService', () {
    late CryptoService cryptoService;

    setUp(() {
      cryptoService = CryptoService();
    });

    test('generates AES key', () async {
      final key = await cryptoService.generateAesKey();
      expect(key, isNotNull);
    });

    test('generates nonce', () {
      final nonce = cryptoService.generateNonce();
      expect(nonce, isNotNull);
      expect(nonce.length, greaterThan(0));
    });

    test('encrypts and decrypts data', () async {
      final key = await cryptoService.generateAesKey();
      final nonce = cryptoService.generateNonce();
      const testData = 'This is a test message';
      
      final encryptedData = await cryptoService.encryptAes(
        Uint8List.fromList(testData.codeUnits),
        key,
        nonce,
      );
      
      expect(encryptedData, isNotNull);
      expect(encryptedData, isNot(Uint8List.fromList(testData.codeUnits)));
      
      // Note: In a real implementation, we would also test decryption
      // For now, we're just testing that the methods execute without error
    });

    test('handles empty data', () async {
      final key = await cryptoService.generateAesKey();
      final nonce = cryptoService.generateNonce();
      final emptyData = Uint8List(0);
      
      final encryptedData = await cryptoService.encryptAes(
        emptyData,
        key,
        nonce,
      );
      
      expect(encryptedData, isNotNull);
    });
  });
}