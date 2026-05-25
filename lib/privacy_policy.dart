import 'package:flutter/material.dart';
import 'constants.dart';
import 'app_localizations.dart';

// ============================================================================
// PANTALLA DE POLÍTICA DE PRIVACIDAD Y CONDICIONES
// ============================================================================

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          loc?.translate('terms_privacy') ??
              'Condiciones y Política de Privacidad',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Encabezado
            Center(
              child: Column(
                children: [
                  Icon(Icons.gavel_outlined, size: 64, color: primaryColor),
                  const SizedBox(height: 16),
                  Text(
                    'Política de Privacidad y Condiciones de Uso',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Última actualización: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Theme.of(context).textTheme.bodySmall?.color,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Sección 1: Introducción
            _buildSection(
              '1. Introducción',
              'Bienvenido a nuestra aplicación de rastreo de pedidos. Al utilizar esta aplicación, aceptas los términos y condiciones descritos en este documento. Por favor, lee cuidadosamente esta política de privacidad.',
            ),

            // Sección 2: Información que Recopilamos
            _buildSection(
              '2. Información que Recopilamos',
              'Recopilamos la siguiente información:\n\n'
                  '• Información de registro: nombre, correo electrónico, teléfono y dirección\n'
                  '• Información de pedidos: detalles de tus envíos y rastreo\n'
                  '• Información de uso: cómo interactúas con nuestra aplicación\n'
                  '• Información del dispositivo: modelo, sistema operativo, identificadores únicos',
            ),

            // Sección 3: Uso de la Información
            _buildSection(
              '3. Uso de la Información',
              'Utilizamos tu información para:\n\n'
                  '• Procesar y rastrear tus pedidos\n'
                  '• Enviarte notificaciones sobre el estado de tus envíos\n'
                  '• Mejorar nuestros servicios y experiencia de usuario\n'
                  '• Comunicarnos contigo sobre actualizaciones o cambios\n'
                  '• Prevenir fraudes y garantizar la seguridad',
            ),

            // Sección 4: Compartir Información
            _buildSection(
              '4. Compartir Información',
              'No vendemos tu información personal. Podemos compartir información con:\n\n'
                  '• Empresas transportadoras para procesar tus envíos\n'
                  '• Proveedores de servicios que nos ayudan a operar la aplicación\n'
                  '• Autoridades legales cuando sea requerido por ley',
            ),

            // Sección 5: Seguridad
            _buildSection(
              '5. Seguridad de los Datos',
              'Implementamos medidas de seguridad técnicas y organizativas apropiadas para proteger tu información personal contra acceso no autorizado, alteración, divulgación o destrucción. Esto incluye:\n\n'
                  '• Encriptación de datos en tránsito y en reposo\n'
                  '• Autenticación segura con tokens JWT\n'
                  '• Acceso restringido a información personal\n'
                  '• Auditorías de seguridad regulares',
            ),

            // Sección 6: Tus Derechos
            _buildSection(
              '6. Tus Derechos',
              'Tienes derecho a:\n\n'
                  '• Acceder a tu información personal\n'
                  '• Corregir información inexacta\n'
                  '• Solicitar la eliminación de tus datos\n'
                  '• Oponerte al procesamiento de tus datos\n'
                  '• Exportar tus datos en un formato estructurado',
            ),

            // Sección 7: Cookies y Tecnologías Similares
            _buildSection(
              '7. Cookies y Tecnologías Similares',
              'Utilizamos tecnologías como cookies y tokens de autenticación para:\n\n'
                  '• Mantener tu sesión activa\n'
                  '• Recordar tus preferencias\n'
                  '• Analizar el uso de la aplicación\n'
                  '• Personalizar tu experiencia',
            ),

            // Sección 8: Notificaciones Push
            _buildSection(
              '8. Notificaciones Push',
              'Con tu consentimiento, enviamos notificaciones push para informarte sobre:\n\n'
                  '• Actualizaciones del estado de tus pedidos\n'
                  '• Entregas programadas\n'
                  '• Mensajes importantes del servicio\n\n'
                  'Puedes desactivar las notificaciones en cualquier momento desde la configuración de tu dispositivo.',
            ),

            // Sección 9: Menores de Edad
            _buildSection(
              '9. Menores de Edad',
              'Nuestra aplicación no está dirigida a menores de 18 años. No recopilamos intencionalmente información de menores de edad. Si eres padre o tutor y crees que tu hijo nos ha proporcionado información, contáctanos para eliminarla.',
            ),

            // Sección 10: Cambios a esta Política
            _buildSection(
              '10. Cambios a esta Política',
              'Podemos actualizar esta política de privacidad ocasionalmente. Te notificaremos sobre cambios significativos mediante:\n\n'
                  '• Una notificación en la aplicación\n'
                  '• Un correo electrónico a tu dirección registrada\n\n'
                  'Tu uso continuado de la aplicación después de los cambios constituye tu aceptación de la nueva política.',
            ),

            // Sección 11: Contacto
            _buildSection(
              '11. Contacto',
              'Si tienes preguntas sobre esta política de privacidad, contáctanos:\n\n'
                  '• Email: soporte@transportadoras.com\n'
                  '• Teléfono: +57 300 123 4567\n'
                  '• Dirección: Bucaramanga, Santander, Colombia',
            ),

            const SizedBox(height: 32),

            // Botón de Aceptación
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: primaryColor),
              ),
              child: Row(
                children: [
                  Icon(Icons.check_circle_outline, color: primaryColor),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Al usar esta aplicación, aceptas nuestra Política de Privacidad y Condiciones de Uso',
                      style: TextStyle(
                        fontSize: 13,
                        color: Theme.of(context).textTheme.bodyMedium?.color,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Builder(
      builder: (context) => Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),
            const SizedBox(height: 8),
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
    );
  }
}
