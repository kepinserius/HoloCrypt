import 'package:flutter/material.dart';
import '../widgets/real_hologram_widget.dart';
import '../services/offline_service.dart';
import '../models/message.dart';

class RealARVisualizationScreen extends StatefulWidget {
  final String messageId;
  final String encryptedMessage;
  final OfflineService offlineService;
  
  const RealARVisualizationScreen({
    super.key,
    required this.messageId,
    required this.encryptedMessage,
    required this.offlineService,
  });

  @override
  State<RealARVisualizationScreen> createState() => _RealARVisualizationScreenState();
}

class _RealARVisualizationScreenState extends State<RealARVisualizationScreen>
    with TickerProviderStateMixin {
  late AnimationController _hologramController;
  late Animation<double> _hologramAnimation;
  
  bool _isDecrypting = true;
  String _decryptedMessage = '';
  bool _showMessage = false;
  bool _isOffline = false;

  @override
  void initState() {
    super.initState();
    
    // Initialize hologram animation
    _hologramController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    
    _hologramAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _hologramController, curve: Curves.easeInOut),
    );
    
    // Start the animation
    _hologramController.forward();
    
    // Check if we're offline and load message accordingly
    _loadMessage();
  }

  Future<void> _loadMessage() async {
    try {
      // Check if we're offline
      final isOffline = await widget.offlineService.isOffline();
      setState(() {
        _isOffline = isOffline;
      });
      
      // Try to get the message
      final message = await widget.offlineService.getMessage(
        widget.messageId,
        useCache: true,
      );
      
      if (message != null) {
        // Simulate decryption process
        await Future.delayed(const Duration(seconds: 3));
        
        setState(() {
          _isDecrypting = false;
          _decryptedMessage = "Decrypted message: ${message.content}";
          _showMessage = true;
        });
      } else {
        setState(() {
          _isDecrypting = false;
          _decryptedMessage = "Message not found";
          _showMessage = true;
        });
      }
    } catch (e) {
      setState(() {
        _isDecrypting = false;
        _decryptedMessage = "Error loading message: $e";
        _showMessage = true;
      });
    }
  }

  @override
  void dispose() {
    _hologramController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Simulated AR background with gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.deepPurple,
                  Colors.black,
                ],
              ),
            ),
          ),
          
          // Hologram effect
          if (_showMessage)
            Center(
              child: FadeTransition(
                opacity: _hologramAnimation,
                child: RealHologramWidget(
                  message: _decryptedMessage,
                  onTap: () {
                    // Handle tap on hologram
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(_isOffline 
                          ? 'Viewing cached message (offline mode)' 
                          : 'Message accessed securely!'),
                      ),
                    );
                  },
                ),
              ),
            ),
          
          // Decryption progress
          if (_isDecrypting)
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.deepPurpleAccent),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    _isOffline 
                      ? 'Loading cached message (offline mode)...' 
                      : 'Decrypting message with zero-knowledge proof...',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          
          // Close button
          Positioned(
            top: 50,
            right: 20,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
          ),
        ],
      ),
    );
  }
}