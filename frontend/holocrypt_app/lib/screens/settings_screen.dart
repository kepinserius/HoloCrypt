import 'package:flutter/material.dart';
import '../services/local_storage_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _offlineMode = false;
  bool _cacheMessages = true;
  final LocalStorageService _localStorageService = LocalStorageService();

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    // In a real implementation, we would load settings from shared preferences
    // For now, we'll just use default values
    setState(() {
      _offlineMode = false;
      _cacheMessages = true;
    });
  }

  Future<void> _saveSettings() async {
    // In a real implementation, we would save settings to shared preferences
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Settings saved')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Offline Mode',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            SwitchListTile(
              title: const Text('Enable Offline Mode'),
              subtitle: const Text('Cache messages for offline viewing'),
              value: _offlineMode,
              onChanged: (bool value) {
                setState(() {
                  _offlineMode = value;
                });
              },
            ),
            const SizedBox(height: 10),
            SwitchListTile(
              title: const Text('Auto-cache Messages'),
              subtitle: const Text('Automatically cache messages for offline use'),
              value: _cacheMessages,
              onChanged: (bool value) {
                setState(() {
                  _cacheMessages = value;
                });
              },
            ),
            const SizedBox(height: 20),
            const Text(
              'Cache Management',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            ListTile(
              title: const Text('Clear Message Cache'),
              subtitle: const Text('Delete all cached messages'),
              trailing: const Icon(Icons.delete),
              onTap: () async {
                await _localStorageService.clearCache();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Cache cleared')),
                );
              },
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saveSettings,
              child: const Text('Save Settings'),
            ),
          ],
        ),
      ),
    );
  }
}