import 'package:cryptography/cryptography.dart';
import 'dart:typed_data';

class CryptoService {
  final AesGcm _aesGcm = AesGcm.with256bits();
  final RsaKeyPair? _rsaKeyPair;
  
  CryptoService({RsaKeyPair? rsaKeyPair}) : _rsaKeyPair = rsaKeyPair;
  
  // Generate a random AES key
  Future<SecretKey> generateAesKey() async {
    return _aesGcm.newSecretKey();
  }
  
  // Encrypt data with AES-GCM
  Future<Uint8List> encryptAes(Uint8List data, SecretKey key, List<int> nonce) async {
    final result = await _aesGcm.encrypt(
      data,
      secretKey: key,
      nonce: nonce,
    );
    return result.concatenation();
  }
  
  // Decrypt data with AES-GCM
  Future<Uint8List> decryptAes(Uint8List encryptedData, SecretKey key, List<int> nonce) async {
    final result = await _aesGcm.decrypt(
      concatenation: encryptedData,
      secretKey: key,
      nonce: nonce,
    );
    return result;
  }
  
  // Generate nonce for AES-GCM
  List<int> generateNonce() {
    return _aesGcm.newNonce();
  }
}