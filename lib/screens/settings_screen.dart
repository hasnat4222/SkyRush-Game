import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../services/audio_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _storage = StorageService.instance;

  Future<void> _confirmReset() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Progress?'),
        content: const Text(
          'This will erase your scores, coins, unlocked characters, themes, '
          'achievements and sound preference. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _storage.resetAll();
      await AudioService.instance.setEnabled(true);
      setState(() {});
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Progress has been reset.')),
        );
      }
    }
  }

  void _showAbout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('About SkyRush'),
        content: const Text(
          'SkyRush v1.3.0\n\n'
          'An original 2D endless arcade flying game built with Flutter '
          'and Dart as a Mobile App Development course project.\n\n'
          'Choose a difficulty, tap to fly, dodge obstacles, collect coins, '
          'unlock characters and sky themes, and use power-ups to survive!',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: const Color(0xFF2C5364),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F2027), Color(0xFF2C5364)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SizedBox(height: 12),
            SwitchListTile(
              tileColor: Colors.black.withValues(alpha: 0.3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              secondary: const Icon(Icons.volume_up, color: Colors.cyanAccent),
              title: const Text(
                'Sound Effects',
                style: TextStyle(color: Colors.white),
              ),
              subtitle: const Text(
                'Coin, power-up, and collision sounds',
                style: TextStyle(color: Colors.white70),
              ),
              value: _storage.soundEnabled,
              onChanged: (enabled) async {
                await AudioService.instance.setEnabled(enabled);
                if (mounted) setState(() {});
              },
            ),
            const SizedBox(height: 12),
            ListTile(
              tileColor: Colors.black.withValues(alpha: 0.3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              leading: const Icon(Icons.restart_alt, color: Colors.redAccent),
              title: const Text(
                'Reset Progress',
                style: TextStyle(color: Colors.white),
              ),
              onTap: _confirmReset,
            ),
            const SizedBox(height: 12),
            ListTile(
              tileColor: Colors.black.withValues(alpha: 0.3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              leading: const Icon(Icons.info_outline, color: Colors.white70),
              title: const Text('About', style: TextStyle(color: Colors.white)),
              onTap: _showAbout,
            ),
          ],
        ),
      ),
    );
  }
}
