import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../services/settings_service.dart';
import 'login_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _settings = SettingsService();

  bool _sound = true;
  bool _music = true;
  bool _vibration = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final sound = await _settings.getSound();
    final music = await _settings.getMusic();
    final vibration = await _settings.getVibration();

    if (!mounted) return;

    setState(() {
      _sound = sound;
      _music = music;
      _vibration = vibration;
    });
  }

  Future<void> _logout() async {
    await GoogleSignIn().signOut();
    await FirebaseAuth.instance.signOut();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [

          /// 🪵 WOOD BACKGROUND
          Positioned.fill(
            child: Image.asset(
              "assets/images/game_bg.png",
              fit: BoxFit.cover,
            ),
          ),

          /// 🌑 DARK OVERLAY
          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.65),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  /// 🔙 HEADER
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back,
                            color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        "SETTINGS",
                        style: TextStyle(
                          color: Colors.orangeAccent,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 3,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  /// ⚙ SETTINGS CARD
                  _gameCard(
                    child: Column(
                      children: [
                        _switchTile(
                          icon: Icons.volume_up,
                          title: "Sound Effects",
                          value: _sound,
                          onChanged: (val) {
                            setState(() => _sound = val);
                            _settings.setSound(val);
                          },
                        ),

                        const Divider(color: Colors.white24),

                        _switchTile(
                          icon: Icons.music_note,
                          title: "Background Music",
                          value: _music,
                          onChanged: (val) {
                            setState(() => _music = val);
                            _settings.setMusic(val);
                          },
                        ),

                        const Divider(color: Colors.white24),

                        _switchTile(
                          icon: Icons.vibration,
                          title: "Vibration",
                          value: _vibration,
                          onChanged: (val) {
                            setState(() => _vibration = val);
                            _settings.setVibration(val);
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  /// ℹ ABOUT
                  _gameCard(
                    child: Row(
                      children: const [
                        Icon(Icons.info_outline,
                            color: Colors.orangeAccent),
                        SizedBox(width: 16),
                        Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              "About",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              "Tap Target v1.0",
                              style: TextStyle(
                                color: Colors.white54,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),

                  /// 🚪 LOGOUT BUTTON
                  GestureDetector(
                    onTap: _logout,
                    child: Container(
                      height: 55,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFFFFB300),
                            Color(0xFFFF5722),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.orange.withOpacity(0.8),
                            blurRadius: 25,
                          )
                        ],
                      ),
                      child: const Center(
                        child: Text(
                          "LOG OUT",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 3,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 🎮 GAME STYLE CARD
  Widget _gameCard({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: Colors.black.withOpacity(0.55),
            border: Border.all(
              color: Colors.orangeAccent,
              width: 1.2,
            ),
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _switchTile({
    required IconData icon,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      children: [
        Icon(icon, color: Colors.orangeAccent),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
            ),
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: Colors.orangeAccent,
        ),
      ],
    );
  }
}