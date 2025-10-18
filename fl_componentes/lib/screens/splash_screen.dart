import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_componentes/services/auth_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    final authService = Provider.of<AuthService>(context, listen: false);

    // Esperar un momento para mostrar el splash
    await Future.delayed(const Duration(milliseconds: 500));

    if (!mounted) return;

    // Verificar si hay sesión activa
    final isLoggedIn = await authService.isLoggedIn();

    if (!mounted) return;

    if (isLoggedIn) {
      // Intentar restaurar el usuario desde el token
      final restored = await authService.checkAuthStatus();

      if (!mounted) return;

      if (restored && authService.currentUser != null) {
        // Sesión válida, ir a heroes
        Navigator.pushReplacementNamed(context, 'heroes');
      } else {
        // Token inválido o expirado, ir a login
        Navigator.pushReplacementNamed(context, 'login');
      }
    } else {
      // No hay sesión, ir a login
      Navigator.pushReplacementNamed(context, 'login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.purple.shade400,
              Colors.deepPurple.shade700,
            ],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.shield,
              size: 100,
              color: Colors.white,
            ),
            const SizedBox(height: 20),
            const Text(
              'Heroes App',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 40),
            const CircularProgressIndicator(
              color: Colors.white,
            ),
          ],
        ),
      ),
    );
  }
}
