import 'package:flutter_test/flutter_test.dart';
import 'package:holocrypt_app/zkp/zkp_service.dart';

void main() {
  group('ZkpService', () {
    late ZkpService zkpService;

    setUp(() {
      zkpService = ZkpService();
    });

    test('generates proof', () async {
      const userId = 'user123';
      const messageId = 'message456';
      
      final result = await zkpService.generateProof(userId, messageId);
      expect(result, isTrue);
    });

    test('verifies proof', () async {
      const proof = 'proof_data';
      const userId = 'user123';
      const messageId = 'message456';
      
      final result = await zkpService.verifyProof(proof, userId, messageId);
      expect(result, isTrue);
    });

    test('handles empty inputs', () async {
      final result1 = await zkpService.generateProof('', '');
      expect(result1, isTrue);
      
      final result2 = await zkpService.verifyProof('', '', '');
      expect(result2, isTrue);
    });
  });
}