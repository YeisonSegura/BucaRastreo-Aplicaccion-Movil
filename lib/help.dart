import 'package:flutter/material.dart';
import 'constants.dart';
import 'app_localizations.dart';
import 'models.dart';
import 'help_chat.dart';
import 'admin_chat.dart';
import 'privacy_policy.dart';
import 'app_info.dart';

// ------------------------------------------
// CLIENTE: CENTRO DE AYUDA (ClientHelpScreen)
// (Basado en la imagen 'Ayuda')
// ------------------------------------------
class ClientHelpScreen extends StatelessWidget {
  final Usuario usuario;
  const ClientHelpScreen({required this.usuario, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)?.translate('help') ?? 'Ayuda'),
        centerTitle: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: <Widget>[
          Text(
            AppLocalizations.of(context)?.translate('help_center') ?? 'Centro de Ayuda',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: textColor),
          ),
          const SizedBox(height: 20),

          // Opciones de ayuda
          _HelpOptionTile(
            icon: Icons.chat_outlined,
            title: usuario.rol == 'admin' ? 'Gestión de Chat' : 'Chat de Soporte',
            subtitle: usuario.rol == 'admin'
                ? 'Administra conversaciones con clientes'
                : 'Chatea con nuestro equipo de soporte',
            onTap: () {
              // Si es admin, mostrar la gestión de chat; si es cliente, mostrar el chat normal
              if (usuario.rol == 'admin') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AdminChatManagementScreen(usuario: usuario),
                  ),
                );
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => HelpChatScreen(usuario: usuario),
                  ),
                );
              }
            },
          ),
          _HelpOptionTile(
            icon: Icons.gavel_outlined,
            title: AppLocalizations.of(context)?.translate('terms_privacy') ?? 'Condiciones y Política de Privacidad',
            subtitle: 'Conoce nuestros términos y políticas',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const PrivacyPolicyScreen(),
                ),
              );
            },
          ),
          _HelpOptionTile(
            icon: Icons.info_outline,
            title: AppLocalizations.of(context)?.translate('app_info') ?? 'Info. de la aplicación',
            subtitle: 'Versión, contacto y más información',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AppInfoScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// Sub-widget: Tile de Opción de Ayuda
class _HelpOptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  const _HelpOptionTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: primaryColor, size: 28),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        subtitle: subtitle != null
            ? Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  subtitle!,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
                  ),
                ),
              )
            : null,
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }
}
