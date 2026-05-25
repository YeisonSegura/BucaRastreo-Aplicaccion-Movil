import 'package:flutter/material.dart';
import 'package:proyectoappmovil/auth_service.dart';
import 'package:proyectoappmovil/login.dart';
import 'package:proyectoappmovil/models.dart';

// ============================================================================
// SPLASH SCREEN - Verifica sesión al iniciar
// ============================================================================

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    // Esperar un poco para mostrar el logo
    await Future.delayed(const Duration(seconds: 2));

    final authService = AuthService();

    if (authService.isLoggedIn) {
      // Hay sesión guardada, convertir datos a Usuario y navegar
      try {
        final userData = authService.userData!;
        final usuario = Usuario.fromJson(userData);

        // Re-registrar el token FCM para asegurar notificaciones
        authService.restoreSession();

        if (!mounted) return;

        // Navegar directamente al home
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => MainNavigationScreen(usuario: usuario),
          ),
        );
      } catch (e) {
        // Si hay error, ir al login
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const AuthScreen()),
        );
      }
    } else {
      // No hay sesión, ir al login
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const AuthScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo de la app
            Image.asset(
              'images/logoinvon.png',
              height: 150,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 40),
            const CircularProgressIndicator(),
            const SizedBox(height: 20),
            const Text(
              'Cargando...',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}
