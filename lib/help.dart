import 'package:flutter/material.dart';
import 'constants.dart';
import 'app_localizations.dart';

// ------------------------------------------
// CLIENTE: CENTRO DE AYUDA (ClientHelpScreen)
// (Basado en la imagen 'Ayuda')
// ------------------------------------------
class ClientHelpScreen extends StatelessWidget {
  const ClientHelpScreen({super.key});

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

          // Opciones de ayuda (como en la imagen)
          _HelpOptionTile(
            icon: Icons.chat_outlined,
            title: AppLocalizations.of(context)?.translate('help_center') ?? 'Centro de Ayuda (FAQs)',
            onTap: () {},
          ),
          _HelpOptionTile(
            icon: Icons.gavel_outlined,
            title: AppLocalizations.of(context)?.translate('terms_privacy') ?? 'Condiciones y Política de Privacidad',
            onTap: () {},
          ),
          _HelpOptionTile(
            icon: Icons.info_outline,
            title: AppLocalizations.of(context)?.translate('app_info') ?? 'Info. de la aplicación',
            onTap: () {},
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
  final VoidCallback onTap;

  const _HelpOptionTile({required this.icon, required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(icon, color: primaryColor),
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }
}
