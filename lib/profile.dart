import 'package:flutter/material.dart';
import 'constants.dart';
import 'models.dart';

// ------------------------------------------
// PANTALLA DE PERFIL DE USUARIO (ProfileScreen)
// Muestra datos personales y permite cambiar contraseña
// ------------------------------------------
class ProfileScreen extends StatefulWidget {
  final Usuario usuario;
  const ProfileScreen({required this.usuario, super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.white;
    final secondaryTextColor = theme.brightness == Brightness.dark
        ? Colors.grey[400]
        : Colors.grey;

    // Obtener el color según el rol
    Color roleColor;
    IconData roleIcon;

    switch (widget.usuario.rol) {
      case 'admin':
        roleColor = primaryColor;
        roleIcon = Icons.admin_panel_settings;
        break;
      case 'bodeguero':
        roleColor = Colors.blue.shade700;
        roleIcon = Icons.business_center;
        break;
      case 'cliente':
        roleColor = successColor;
        roleIcon = Icons.person;
        break;
      default:
        roleColor = Colors.grey;
        roleIcon = Icons.person_outline;
    }

    // Obtener iniciales
    final iniciales = widget.usuario.nombres
        .split(' ')
        .map((n) => n[0])
        .take(2)
        .join();

    return Scaffold(
      appBar: AppBar(title: const Text('Mi Perfil'), centerTitle: false),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),

            // Avatar grande
            CircleAvatar(
              backgroundColor: roleColor,
              radius: 60,
              child: Text(
                iniciales,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 36,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Nombre
            Text(
              widget.usuario.nombres,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),

            // Badge de rol
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: roleColor.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: roleColor),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(roleIcon, color: roleColor, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    widget.usuario.rol.toUpperCase(),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: roleColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // Información personal
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Información Personal',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
            ),
            const Divider(height: 20),

            // Tarjetas de información
            _InfoCard(
              icon: Icons.badge_outlined,
              label: 'Número de Documento',
              value: widget.usuario.numeroDocumento ?? 'No registrado',
            ),
            _InfoCard(
              icon: Icons.email_outlined,
              label: 'Correo Electrónico',
              value:
                  widget.usuario.correo ??
                  widget.usuario.email ??
                  'No registrado',
            ),
            _InfoCard(
              icon: Icons.location_city_outlined,
              label: 'Ciudad',
              value: widget.usuario.ciudad ?? 'No especificada',
            ),
            _InfoCard(
              icon: Icons.phone_outlined,
              label: 'Teléfono',
              value: widget.usuario.telefono ?? 'No registrado',
              isPlaceholder: widget.usuario.telefono == null,
            ),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }
}

// Sub-widget: Tarjeta de información
class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isPlaceholder;

  const _InfoCard({
    required this.icon,
    required this.label,
    required this.value,
    this.isPlaceholder = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.white;
    final secondaryTextColor = theme.brightness == Brightness.dark
        ? Colors.grey[400]
        : Colors.grey;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: primaryColor, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      color: secondaryTextColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 16,
                      color: isPlaceholder ? secondaryTextColor : textColor,
                      fontWeight: FontWeight.bold,
                      fontStyle: isPlaceholder
                          ? FontStyle.italic
                          : FontStyle.normal,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
