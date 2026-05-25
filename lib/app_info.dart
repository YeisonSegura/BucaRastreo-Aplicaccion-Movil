import 'package:flutter/material.dart';
import 'constants.dart';
import 'app_localizations.dart';

// ============================================================================
// PANTALLA DE INFORMACIÓN DE LA APLICACIÓN
// ============================================================================

class AppInfoScreen extends StatelessWidget {
  const AppInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          loc?.translate('app_info') ?? 'Información de la Aplicación',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Logo y nombre de la app
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: primaryColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.local_shipping, size: 80, color: primaryColor),
            ),
            const SizedBox(height: 24),

            Text(
              'BucaRastreo',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),
            const SizedBox(height: 8),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: successColor.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Versión 1.0.0',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: successColor,
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Descripción
            _buildInfoCard(
              icon: Icons.info_outline,
              title: 'Acerca de',
              content:
                  'BucaRastreo es una aplicación móvil diseñada para facilitar el seguimiento y gestión de pedidos con múltiples transportadoras. Permite a los usuarios rastrear sus envíos en tiempo real, recibir notificaciones de actualizaciones y gestionar sus pedidos de manera eficiente.',
            ),

            // Características principales
            _buildInfoCard(
              icon: Icons.star_outline,
              title: 'Características Principales',
              content:
                  '• Rastreo en tiempo real de pedidos\n'
                  '• Notificaciones push de actualizaciones\n'
                  '• Confirmación de entrega mediante QR\n'
                  '• Soporte para múltiples transportadoras\n'
                  '• Chat de soporte integrado\n'
                  '• Historial completo de pedidos\n'
                  '• Interfaz intuitiva y fácil de usar',
            ),

            // Transportadoras compatibles
            _buildInfoCard(
              icon: Icons.business,
              title: 'Transportadoras Compatibles',
              content:
                  'Trabajamos con las principales empresas de transporte:\n\n'
                  '• Copetran\n'
                  '• Cotrasmagdalena\n'
                  '• Trasmoralar',
            ),

            // Tecnología
            _buildInfoCard(
              icon: Icons.code,
              title: 'Tecnología',
              content:
                  'Desarrollado con Flutter para Android e iOS\n'
                  'Backend con Node.js y PostgreSQL\n'
                  'Notificaciones con Firebase Cloud Messaging\n'
                  'Autenticación segura con JWT',
            ),

            // Equipo de desarrollo
            _buildInfoCard(
              icon: Icons.people_outline,
              title: 'Equipo de Desarrollo',
              content:
                  'Desarrollado por estudiantes de Ingeniería de Sistemas de las Unidades Tecnológicas de Santander (UTS)\n\n'
                  'Proyecto de Desarrollo de Aplicaciones Móviles\n'
                  'Bucaramanga, Santander - Colombia',
            ),

            // Contacto
            _buildInfoCard(
              icon: Icons.contact_support_outlined,
              title: 'Soporte y Contacto',
              content:
                  'Si necesitas ayuda o tienes alguna pregunta:\n\n'
                  '📧 Email: soporte@bucarastreo.com\n'
                  '📱 WhatsApp: +57 300 123 4567\n'
                  '🌐 Web: www.bucarastreo.com\n\n'
                  'Horario de atención:\n'
                  'Lunes a Viernes: 8:00 AM - 6:00 PM\n'
                  'Sábados: 9:00 AM - 1:00 PM',
            ),

            const SizedBox(height: 32),

            // Copyright
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    '© ${DateTime.now().year} BucaRastreo',
                    style: TextStyle(
                      fontSize: 14,
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Todos los derechos reservados',
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).textTheme.bodySmall?.color,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Botones de acción
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _ActionButton(
                  icon: Icons.rate_review_outlined,
                  label: 'Calificar',
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          '¡Gracias por tu apoyo! Redirigiendo a la tienda...',
                        ),
                        backgroundColor: successColor,
                      ),
                    );
                  },
                ),
                _ActionButton(
                  icon: Icons.share_outlined,
                  label: 'Compartir',
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Compartiendo aplicación...'),
                        backgroundColor: primaryColor,
                      ),
                    );
                  },
                ),
                _ActionButton(
                  icon: Icons.bug_report_outlined,
                  label: 'Reportar',
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Abriendo formulario de reporte...'),
                        backgroundColor: warningColor,
                      ),
                    );
                  },
                ),
              ],
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String content,
  }) {
    return Builder(
      builder: (context) => Card(
        margin: const EdgeInsets.only(bottom: 16),
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, color: primaryColor, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                content,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.6,
                  color: Theme.of(context).textTheme.bodyMedium?.color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// WIDGET: BOTÓN DE ACCIÓN
// ============================================================================

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: primaryColor),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: primaryColor),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: primaryColor),
          ),
        ],
      ),
    );
  }
}
