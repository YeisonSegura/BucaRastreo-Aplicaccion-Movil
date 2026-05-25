import 'package:flutter/material.dart';
import 'constants.dart';
import 'models.dart';
import 'profile.dart';

// Widget reutilizable para mostrar avatar de usuario con iniciales y rol
class UserAvatar extends StatelessWidget {
  final Usuario usuario;
  final bool mostrarRol; // Si es false, solo muestra el nombre (para clientes)

  const UserAvatar({required this.usuario, this.mostrarRol = true, super.key});

  @override
  Widget build(BuildContext context) {
    // Obtener iniciales del nombre
    final iniciales = usuario.nombres
        .split(' ')
        .map((n) => n[0])
        .take(2)
        .join();

    // Color según el rol
    Color colorFondo;

    switch (usuario.rol) {
      case 'admin':
        colorFondo = primaryColor;
        break;
      case 'bodeguero':
        colorFondo = Colors.teal.shade700;
        break;
      case 'cliente':
        colorFondo = successColor;
        break;
      default:
        colorFondo = Colors.grey;
    }

    return GestureDetector(
      onTap: () {
        // Navegar a la pantalla de perfil
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProfileScreen(usuario: usuario),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.only(right: 16.0),
        child: CircleAvatar(
          backgroundColor: colorFondo,
          radius: 20,
          child: Text(
            iniciales,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }
}
