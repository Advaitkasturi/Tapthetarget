import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _loading = false;

  @override
  void initState() {
    super.initState();

    /// 🔑 AUTH STATE LISTENER
    FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null && mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      }
    });
  }

  /// 🔵 GOOGLE LOGIN
  Future<void> _googleLogin() async {
    setState(() => _loading = true);

    try {
      await AuthService().signInWithGoogle();
    } catch (e) {
      _showError('Google sign-in failed');
    }

    if (mounted) setState(() => _loading = false);
  }

  /// 🕶️ GUEST LOGIN
  Future<void> _guestLogin() async {
    final controller = TextEditingController();

    final name = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.black,
        title: const Text(
          'Choose your codename',
          style: TextStyle(color: Colors.white),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Shadow',
            hintStyle: TextStyle(color: Colors.white54),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.white38),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.redAccent),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () =>
                Navigator.pop(context, controller.text.trim()),
            child: const Text('Enter'),
          ),
        ],
      ),
    );

    if (name == null || name.isEmpty) return;

    setState(() => _loading = true);

    try {
      await AuthService().signInAsGuest(name);
    } catch (e) {
      _showError('Guest login failed');
    }

    if (mounted) setState(() => _loading = false);
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          /// 🖼️ BACKGROUND IMAGE (UPDATED)
          Positioned.fill(
            child: Image.asset(
              'assets/images/login_screen_bg.png',
              fit: BoxFit.cover,
            ),
          ),

          /// 🕵️ CONTENT
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Text(
                  '',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    letterSpacing: 5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '',
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontSize: 58,
                    letterSpacing: 10,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),

          /// 🔘 BUTTONS
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 80),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _AuthButton(
                    text: 'Sign in with Google',
                    icon: Icons.g_mobiledata,
                    filled: true,
                    onTap: _googleLogin,
                  ),
                  const SizedBox(height: 22),
                  _AuthButton(
                    text: 'Play as Guest',
                    icon: Icons.person_outline,
                    filled: false,
                    onTap: _guestLogin,
                  ),
                ],
              ),
            ),
          ),

          /// ⏳ LOADER
          if (_loading)
            Container(
              color: Colors.black.withOpacity(0.75),
              child: const Center(
                child: CircularProgressIndicator(
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// 🔘 Shared Auth Button
class _AuthButton extends StatelessWidget {
  final String text;
  final IconData icon;
  final bool filled;
  final VoidCallback onTap;

  const _AuthButton({
    required this.text,
    required this.icon,
    required this.filled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 320,
        height: 56,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: filled ? Colors.white : Colors.transparent,
          border: filled
              ? null
              : Border.all(color: Colors.white54, width: 2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: filled ? Colors.black : Colors.white),
            const SizedBox(width: 10),
            Text(
              text,
              style: TextStyle(
                color: filled ? Colors.black : Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

