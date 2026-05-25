import 'package:flutter/material.dart';
import 'constants.dart';
import 'models.dart';

// ==========================================
// SERVICIO DE NOTIFICACIÓN DE BIENVENIDA
// ==========================================

class WelcomeNotificationService {
  static final WelcomeNotificationService _instance =
      WelcomeNotificationService._internal();
  factory WelcomeNotificationService() => _instance;
  WelcomeNotificationService._internal();

  // Set para rastrear usuarios que ya vieron la notificación en esta sesión
  final Set<int> _usuariosNotificados = {};

  // Verificar si el usuario ya vio la notificación
  bool yaVioNotificacion(int usuarioId) {
    return _usuariosNotificados.contains(usuarioId);
  }

  // Marcar usuario como notificado
  void marcarComoNotificado(int usuarioId) {
    _usuariosNotificados.add(usuarioId);
  }

  // Mostrar notificación de bienvenida
  void mostrarBienvenida(BuildContext context, Usuario usuario) {
    // Si ya vio la notificación, no mostrar de nuevo
    if (yaVioNotificacion(usuario.id)) {
      return;
    }

    // Esperar a que el widget esté construido
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) {
        _mostrarDialogBienvenida(context, usuario);
        marcarComoNotificado(usuario.id);
      }
    });
  }

  void _mostrarDialogBienvenida(BuildContext context, Usuario usuario) {
    final contenido = _obtenerContenidoPorRol(usuario.rol);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 5,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header con color según el rol
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: contenido['gradientColors'] as List<Color>,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        contenido['icon'] as IconData,
                        size: 60,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '¡Bienvenido${usuario.rol == 'cliente' ? '' : '/a'}, ${usuario.nombres.split(' ')[0]}!',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          contenido['rolLabel'] as String,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Contenido
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        contenido['titulo'] as String,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        contenido['mensaje'] as String,
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.grey[700],
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Características rápidas
                      ...((contenido['caracteristicas']
                              as List<Map<String, dynamic>>)
                          .map((caract) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color:
                                          (contenido['gradientColors']
                                                  as List<Color>)[0]
                                              .withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Icon(
                                      caract['icon'] as IconData,
                                      size: 20,
                                      color:
                                          (contenido['gradientColors']
                                              as List<Color>)[0],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          caract['titulo'] as String,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                        Text(
                                          caract['descripcion'] as String,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          })
                          .toList()),

                      const SizedBox(height: 20),

                      // Botón de comenzar
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                (contenido['gradientColors'] as List<Color>)[0],
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 2,
                          ),
                          child: const Text(
                            '¡Comenzar!',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Map<String, dynamic> _obtenerContenidoPorRol(String rol) {
    switch (rol) {
      case 'cliente':
        return {
          'icon': Icons.person_outline,
          'gradientColors': [successColor, Color(0xFF00A868)],
          'rolLabel': 'CLIENTE',
          'titulo': 'Tu espacio de seguimiento',
          'mensaje':
              'Estamos felices de tenerte aquí. Ahora podrás rastrear tus pedidos en tiempo real y estar al tanto de cada detalle.',
          'caracteristicas': [
            {
              'icon': Icons.search,
              'titulo': 'Buscar pedidos',
              'descripcion': 'Rastrea tus envíos por número de guía',
            },
            {
              'icon': Icons.notifications_active,
              'titulo': 'Notificaciones',
              'descripcion': 'Recibe actualizaciones de tus pedidos',
            },
            {
              'icon': Icons.history,
              'titulo': 'Historial',
              'descripcion': 'Consulta todos tus pedidos anteriores',
            },
          ],
        };

      case 'bodeguero':
        return {
          'icon': Icons.business_center,
          'gradientColors': [Colors.teal.shade700, Colors.teal.shade900],
          'rolLabel': 'BODEGUERO',
          'titulo': 'Panel de gestión',
          'mensaje':
              'Bienvenido a tu espacio de trabajo. Aquí podrás gestionar pedidos, asignar números de guía y hacer seguimiento de los envíos.',
          'caracteristicas': [
            {
              'icon': Icons.pin_outlined,
              'titulo': 'Asignar guías',
              'descripcion': 'Registra números de guía para los pedidos',
            },
            {
              'icon': Icons.inventory,
              'titulo': 'Gestionar pedidos',
              'descripcion': 'Visualiza y actualiza el estado de los pedidos',
            },
            {
              'icon': Icons.local_shipping_outlined,
              'titulo': 'Control de envíos',
              'descripcion':
                  'Monitorea los pedidos entregados a transportadoras',
            },
          ],
        };

      case 'admin':
        return {
          'icon': Icons.admin_panel_settings,
          'gradientColors': [primaryColor, Color(0xFFA80030)],
          'rolLabel': 'ADMINISTRADOR',
          'titulo': 'Panel de administración',
          'mensaje':
              'Bienvenido al centro de control. Tienes acceso completo para gestionar todos los pedidos del sistema.',
          'caracteristicas': [
            {
              'icon': Icons.edit_note,
              'titulo': 'Actualizar estados',
              'descripcion': 'Modifica el estado de cualquier pedido',
            },
            {
              'icon': Icons.dashboard,
              'titulo': 'Vista general',
              'descripcion': 'Supervisa todas las operaciones',
            },
            {
              'icon': Icons.local_shipping,
              'titulo': 'Gestión de envíos',
              'descripcion': 'Control total de transportadoras',
            },
          ],
        };

      default:
        return {
          'icon': Icons.person,
          'gradientColors': [Colors.grey, Colors.grey.shade700],
          'rolLabel': 'USUARIO',
          'titulo': 'Bienvenido',
          'mensaje': 'Gracias por usar nuestra aplicación.',
          'caracteristicas': [],
        };
    }
  }
}
