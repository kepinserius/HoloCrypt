import 'package:flutter/material.dart';
import 'package:arcore_flutter_plugin/arcore_flutter_plugin.dart';
import 'package:arkit_plugin/arkit_plugin.dart';
import 'dart:io' show Platform;
import '../ar/ar_service.dart';
import '../services/offline_service.dart';
import '../services/api_service.dart';
import '../services/local_storage_service.dart';
import 'ar_visualization_screen.dart';

class ARCameraScreen extends StatefulWidget {
  const ARCameraScreen({super.key});

  @override
  State<ARCameraScreen> createState() => _ARCameraScreenState();
}

class _ARCameraScreenState extends State<ARCameraScreen> {
  late ARService _arService;
  bool _isDetecting = false;
  String _status = "Point your camera at a HoloCrypt marker";
  
  // For now, we'll create a simple offline service
  // In a real app, this would be injected
  late OfflineService _offlineService;

  @override
  void initState() {
    super.initState();
    _arService = ARService();
    _offlineService = OfflineService(
      ApiService('http://localhost:8000'),
      LocalStorageService(),
    );
    _initializeAR();
  }

  Future<void> _initializeAR() async {
    setState(() {
      _status = "Initializing AR...";
    });
    
    try {
      await _arService.initialize();
      setState(() {
        _status = "AR initialized. Point your camera at a HoloCrypt marker";
      });
    } catch (e) {
      setState(() {
        _status = "Failed to initialize AR: $e";
      });
    }
  }

  Future<void> _startDetection() async {
    if (_isDetecting) return;
    
    setState(() {
      _isDetecting = true;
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
          _isDetecting = false;
          _status = "No marker detected. Try again.";
        });
      }
    } catch (e) {
      setState(() {
        _isDetecting = false;
        _status = "Detection failed: $e";
      });
    }
  }

  void _displayMessage(String markerId) {
    // In a real app, we would fetch and decrypt the message here
    // For now, we'll just simulate it
    _arService.displayHologram(markerId);
    
    // Navigate to the AR visualization screen
    Future.delayed(const Duration(seconds: 1), () {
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
          _isDetecting = false;
          _status = "Point your camera at another HoloCrypt marker";
        });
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
      appBar: AppBar(
        title: const Text('AR Viewer'),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // AR camera view (this would be replaced with actual AR view)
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
          // AR overlay would go here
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