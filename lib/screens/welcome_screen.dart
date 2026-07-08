import 'package:flutter/material.dart';
import 'auth_screen.dart';
import 'main_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),

              const Icon(Icons.hearing, size: 100, color: Colors.white),
              const SizedBox(height: 24),

              const Text(
                'Tinnitus',
                style: TextStyle(
                  fontSize: 32,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),
              const Text('Apaisement sonore',
                  style: TextStyle(color: Colors.white70)),

              const Spacer(),

              _btn(
                'Créer un compte',
                    () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AuthScreen(isLogin: false),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _btn(
                'Se connecter',
                    () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AuthScreen(isLogin: true),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              TextButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const MainScreen(isGuest: true),
                    ),
                  );
                },
                child: const Text(
                  'Continuer en invité',
                  style: TextStyle(color: Colors.white54),
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _btn(String text, VoidCallback onTap) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: Text(text),
      ),
    );
  }
}
