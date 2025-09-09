import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:typed_data';
import '../services/api_service.dart';
import '../crypto/crypto_service.dart';
import '../zkp/zkp_service.dart';

class CreateMessageScreen extends StatefulWidget {
  const CreateMessageScreen({super.key});

  @override
  State<CreateMessageScreen> createState() => _CreateMessageScreenState();
}

class _CreateMessageScreenState extends State<CreateMessageScreen> {
  final TextEditingController _messageController = TextEditingController();
  final TextEditingController _recipientController = TextEditingController();
  
  String _selectedMarkerType = 'qr';
  bool _isCreating = false;
  String _status = '';
  
  final ApiService _apiService = ApiService('http://localhost:8000');
  final CryptoService _cryptoService = CryptoService();
  final ZkpService _zkpService = ZkpService();

  @override
  void dispose() {
    _messageController.dispose();
    _recipientController.dispose();
    super.dispose();
  }

  Future<void> _createMessage() async {
    if (_messageController.text.isEmpty) {
      setState(() {
        _status = 'Please enter a message';
      });
      return;
    }
    
    setState(() {
      _isCreating = true;
      _status = 'Creating secure message...';
    });
    
    try {
      // Step 1: Encrypt the message
      setState(() {
        _status = 'Encrypting message...';
      });
      
      // Generate AES key and nonce
      final key = await _cryptoService.generateAesKey();
      final nonce = _cryptoService.generateNonce();
      
      // Encrypt the message
      final encryptedMessage = await _cryptoService.encryptAes(
        Uint8List.fromList(_messageController.text.codeUnits),
        key,
        nonce,
      );
      
      // Step 2: Upload to backend
      setState(() {
        _status = 'Uploading encrypted message...';
      });
      
      final markerId = await _apiService.uploadMarker(
        _selectedMarkerType,
        base64Encode(encryptedMessage),
      );
      
      if (markerId == null) {
        throw Exception('Failed to upload marker');
      }
      
      final messageId = await _apiService.createMessage(
        base64Encode(encryptedMessage),
        markerId,
        '', // In a real implementation, we would send the encrypted key
      );
      
      if (messageId == null) {
        throw Exception('Failed to create message');
      }
      
      // Step 3: Generate marker
      setState(() {
        _status = 'Generating marker...';
      });
      
      // In a real implementation, we would generate an actual marker
      // For now, we'll just show a success message
      setState(() {
        _isCreating = false;
        _status = 'Message created successfully!';
      });
      
      // Show success dialog
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text("Success"),
            content: Text("Your secret message has been created. Share the $_selectedMarkerType marker with your recipient."),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pop(); // Go back to home screen
                },
                child: const Text("OK"),
              ),
            ],
          );
        },
      );
    } catch (e) {
      setState(() {
        _isCreating = false;
        _status = 'Error: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Secret Message'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _messageController,
              decoration: const InputDecoration(
                labelText: 'Secret Message',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _recipientController,
              decoration: const InputDecoration(
                labelText: 'Recipient (username)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Marker Type',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'qr', label: Text('QR Code')),
                ButtonSegment(value: 'image', label: Text('Image')),
                ButtonSegment(value: 'hologram', label: Text('Hologram')),
              ],
              selected: {_selectedMarkerType},
              onSelectionChanged: (Set<String> newSelection) {
                setState(() {
                  _selectedMarkerType = newSelection.first;
                });
              },
            ),
            const SizedBox(height: 16),
            if (_status.isNotEmpty)
              Text(
                _status,
                style: TextStyle(
                  color: _status.startsWith('Error') ? Colors.red : Colors.green,
                ),
              ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _isCreating ? null : _createMessage,
              child: _isCreating
                  ? const CircularProgressIndicator()
                  : const Text('Encrypt and Send'),
            ),
          ],
        ),
      ),
    );
  }
}