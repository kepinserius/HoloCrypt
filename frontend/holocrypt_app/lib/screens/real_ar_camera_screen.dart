import 'package:flutter/material.dart';
import 'package:arcore_flutter_plugin/arcore_flutter_plugin.dart';
import 'package:arkit_plugin/arkit_plugin.dart';
import 'dart:io' show Platform;
import '../ar/real_ar_service.dart';
import '../services/offline_service.dart';
import '../services/api_service.dart';
import '../services/local_storage_service.dart';
import 'ar_visualization_screen.dart';

class RealARCameraScreen extends StatefulWidget {
  const RealARCameraScreen({super.key});

  @override
  State<RealARCameraScreen> createState() => _RealARCameraScreenState();
}

class _RealARCameraScreenState extends State<RealARCameraScreen> {
  late RealARService _arService;
  String _status = "Initializing AR...";
  bool _isArCoreSupported = false;
  bool _isArKitSupported = false;
  
  // For now, we'll create a simple offline service
  // In a real app, this would be injected
  late OfflineService _offlineService;

  @override
  void initState() {
    super.initState();
    _arService = RealARService();
    _offlineService = OfflineService(
      ApiService('http://localhost:8000'),
      LocalStorageService(),
    );
    
    // Check platform support
    if (Platform.isAndroid) {
      _isArCoreSupported = true;
    } else if (Platform.isIOS) {
      _isArKitSupported = true;
    }
    
    _initializeAR();
  }

  Future<void> _initializeAR() async {
    setState(() {
      _status = "Initializing AR...";
    });
    
    try {
      // In a real implementation, we would initialize the AR session
      setState(() {
        _status = "AR initialized. Point your camera at a HoloCrypt marker";
      });
    } catch (e) {
      setState(() {
        _status = "Failed to initialize AR: $e";
      });
    }
  }

  void _onArCoreCreated(ArCoreController controller) {
    // In a real implementation, we would set up ARCore
    // _arService.initializeARCore(controller);
  }

  void _onArKitCreated(ARKitController controller) {
    // In a real implementation, we would set up ARKit
    // _arService.initializeARKit(controller);
  }

  Future<void> _startDetection() async {
    setState(() {
      _status = "Detecting marker...";
    });
    
    try {
      final markerId = await _arService.detectMarker();
      if (markerId != null) {
        setState(() {
          _status = "Marker detected! Loading message...";
        });
        // Navigate to message display
        _displayMessage(markerId);
      } else {
        setState(() {
          _status = "No marker detected. Try again.";
        });
      }
    } catch (e) {
      setState(() {
        _status = "Detection failed: $e";
      });
    }
  }

  void _displayMessage(String markerId) {
    // In a real app, we would fetch and decrypt the message here
    _arService.displayHologram(markerId);
    
    // Navigate to the AR visualization screen
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ARVisualizationScreen(
          messageId: markerId,
          encryptedMessage: "encrypted_message_data_here",
          offlineService: _offlineService,
        ),
      ),
    ).then((_) {
      setState(() {
        _status = "Point your camera at another HoloCrypt marker";
      });
    });
  }

  @override
  void dispose() {
    _arService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // AR view
          if (_isArCoreSupported)
            ArCoreView(
              onArCoreViewCreated: _onArCoreCreated,
            )
          else if (_isArKitSupported)
            ARKitSceneView(
              onARKitViewCreated: _onArKitCreated,
            )
          else
            Container(
              color: Colors.black,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.camera_alt,
                      size: 100,
                      color: Colors.white54,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      _status,
                      style: const TextStyle(
                        fontSize: 18,
                        color: Colors.white70,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          
          // Status overlay
          Positioned(
            top: 50,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(16),
              color: Colors.black54,
              child: Text(
                _status,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          
          // Controls
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                FloatingActionButton(
                  onPressed: () {
                    // Toggle flash
                  },
                  child: const Icon(Icons.flash_on),
                ),
                FloatingActionButton(
                  onPressed: _startDetection,
                  child: const Icon(Icons.camera),
                ),
                FloatingActionButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Icon(Icons.close),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}