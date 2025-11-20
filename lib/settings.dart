import 'package:provider/provider.dart';
import 'theme_provider.dart';
import 'language_provider.dart';
import 'app_localizations.dart';
import 'package:flutter/material.dart';
import 'constants.dart';
import 'models.dart';
import 'login.dart';
import 'profile.dart';
import 'notification_service.dart';
import 'auth_service.dart';
import 'change_password.dart';

// ------------------------------------------
// CLIENTE: AJUSTES (ClientSettingsScreen)
// ------------------------------------------
class ClientSettingsScreen extends StatelessWidget {
  final Usuario usuario;
  const ClientSettingsScreen({required this.usuario, super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(loc.translate('settings')), centerTitle: false),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Búsqueda (Simulación)
            Padding(
              padding: const EdgeInsets.only(bottom: 20.0),
              child: TextField(
                decoration: InputDecoration(
                  hintText: loc.translate('search'),
                  prefixIcon: const Icon(Icons.search),
                  border: const OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 10),
                ),
              ),
            ),

            Text(
              loc.translate('settings_and_configuration'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor),
            ),
            const Divider(),

            // Opciones de ajustes
            _SettingsTile(
              icon: Icons.notifications_none,
              title: loc.translate('notifications'),
              subtitle: loc.translate('notifications_menu'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const NotificationsSettingsScreen(),
                  ),
                );
              },
            ),
            _SettingsTile(
              icon: Icons.language_outlined,
              title: loc.translate('language'),
              subtitle: loc.translate('language_settings'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const LanguageSettingsScreen(),
                  ),
                );
              },
            ),

            const SizedBox(height: 20),
            Text(
              loc.translate('account'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor),
            ),
            const Divider(),

            _SettingsTile(
              icon: Icons.person_outline,
              title: loc.translate('my_profile'),
              subtitle: loc.translate('view_edit_personal_info'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProfileScreen(usuario: usuario),
                  ),
                );
              },
            ),
            _SettingsTile(
              icon: Icons.account_circle_outlined,
              title: loc.translate('manage_account'),
              subtitle: loc.translate('manage_your_account'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ManageAccountScreen(usuario: usuario),
                  ),
                );
              },
            ),
            _SettingsTile(
              icon: Icons.brightness_6_outlined,
              title: loc.translate('theme'),
              subtitle: loc.translate('choose_theme'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ThemeSettingsScreen(),
                  ),
                );
              },
            ),

            // Cerrar Sesión
            _SettingsTile(
              icon: Icons.logout_outlined,
              title: loc.translate('log_out'),
              color: primaryColor,
              onTap: () async {
                // Cerrar sesión (eliminar token y datos guardados)
                await AuthService().logout();

                // Navegar al login y eliminar toda la pila de navegación
                if (!context.mounted) return;
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const AuthScreen()),
                  (Route<dynamic> route) => false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// Sub-widget: Tile de Configuración
class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Color? color;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(icon, color: color ?? primaryColor),
        title: Text(title, style: TextStyle(color: color ?? textColor)),
        subtitle: subtitle != null ? Text(subtitle!) : null,
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: Colors.grey,
        ),
        onTap: onTap,
      ),
    );
  }
}

// ==========================================
// PANTALLA DE CONFIGURACIÓN DE NOTIFICACIONES
// ==========================================
class NotificationsSettingsScreen extends StatefulWidget {
  const NotificationsSettingsScreen({super.key});

  @override
  State<NotificationsSettingsScreen> createState() =>
      _NotificationsSettingsScreenState();
}

class _NotificationsSettingsScreenState
    extends State<NotificationsSettingsScreen> {
  bool _pedidosActualizados = true;
  bool _promociones = false;
  bool _mensajes = true;
  bool _recordatorios = true;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(loc.translate('notifications')), centerTitle: false),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Text(
            loc.translate('manage_notifications'),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor),
          ),
          const SizedBox(height: 8),
          Text(
            loc.translate('enable_disable_notifications'),
            style: const TextStyle(color: Colors.grey, fontSize: 14),
          ),
          const Divider(height: 30),
          _NotificationToggle(
            title: loc.translate('order_updates'),
            subtitle: loc.translate('receive_order_updates'),
            value: _pedidosActualizados,
            onChanged: (value) {
              setState(() => _pedidosActualizados = value);
            },
          ),
          _NotificationToggle(
            title: loc.translate('promotions_offers'),
            subtitle: loc.translate('receive_promotions'),
            value: _promociones,
            onChanged: (value) {
              setState(() => _promociones = value);
            },
          ),
          _NotificationToggle(
            title: loc.translate('messages'),
            subtitle: loc.translate('receive_support_messages'),
            value: _mensajes,
            onChanged: (value) {
              setState(() => _mensajes = value);
            },
          ),
          _NotificationToggle(
            title: loc.translate('reminders'),
            subtitle: loc.translate('receive_reminders'),
            value: _recordatorios,
            onChanged: (value) {
              setState(() => _recordatorios = value);
            },
          ),
          const SizedBox(height: 30),
          const Divider(),
          const SizedBox(height: 10),
          // Sección de prueba de notificaciones
          Text(
            '🔔 Probar Notificaciones',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () async {
              final notificationService = NotificationService();
              final hasPermission = await notificationService.hasPermissions();

              if (!hasPermission) {
                final granted = await notificationService.requestPermissions();
                if (!granted) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('⚠️ Permisos de notificación denegados'),
                        backgroundColor: Colors.orange,
                      ),
                    );
                  }
                  return;
                }
              }

              await notificationService.showNotification(
                id: 1,
                title: '📦 Prueba de Notificación',
                body: '¡Las notificaciones están funcionando correctamente!',
                payload: 'test',
              );

              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('✅ Notificación enviada'),
                    backgroundColor: successColor,
                  ),
                );
              }
            },
            icon: const Icon(Icons.notifications_active),
            label: const Text('Enviar Notificación de Prueba'),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () async {
              final notificationService = NotificationService();
              await notificationService.showOrderUpdateNotification(
                orderId: 12345,
                status: 'En Camino',
                message: 'Tu pedido #12345 está en camino y llegará pronto.',
              );

              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('✅ Notificación de pedido enviada'),
                    backgroundColor: successColor,
                  ),
                );
              }
            },
            icon: const Icon(Icons.local_shipping),
            label: const Text('Simular Actualización de Pedido'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () async {
              final notificationService = NotificationService();
              final pending = await notificationService.getPendingNotifications();

              if (mounted) {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Notificaciones Pendientes'),
                    content: Text(
                      pending.isEmpty
                          ? 'No hay notificaciones pendientes'
                          : 'Hay ${pending.length} notificaciones pendientes',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cerrar'),
                      ),
                    ],
                  ),
                );
              }
            },
            icon: const Icon(Icons.info_outline),
            label: const Text('Ver Notificaciones Pendientes'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationToggle extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _NotificationToggle({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      child: SwitchListTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 13)),
        value: value,
        activeTrackColor: primaryColor,
        activeThumbColor: Colors.white,
        onChanged: onChanged,
      ),
    );
  }
}

// ==========================================
// PANTALLA DE CONFIGURACIÓN DE IDIOMA
// ==========================================
class LanguageSettingsScreen extends StatefulWidget {
  const LanguageSettingsScreen({super.key});

  @override
  State<LanguageSettingsScreen> createState() => _LanguageSettingsScreenState();
}

class _LanguageSettingsScreenState extends State<LanguageSettingsScreen> {
  String _idiomaSeleccionado = 'Español';

  final List<Map<String, String>> _idiomas = [
    {'nombre': 'Español', 'codigo': 'es', 'bandera': '🇪🇸'},
    {'nombre': 'English', 'codigo': 'en', 'bandera': '🇺🇸'},
  ];

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(loc.translate('language')), centerTitle: false),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Text(
            loc.translate('select_language'),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor),
          ),
          const SizedBox(height: 8),
          Text(
            loc.translate('choose_app_language'),
            style: const TextStyle(color: Colors.grey, fontSize: 14),
          ),
          const Divider(height: 30),
          ..._idiomas.map((idioma) {
            final isSelected = _idiomaSeleccionado == idioma['nombre'];
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              elevation: isSelected ? 3 : 1,
              color: isSelected ? primaryColor.withValues(alpha: 0.1) : null,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: isSelected ? primaryColor : Colors.transparent,
                  width: 2,
                ),
              ),
              child: ListTile(
                leading: Text(
                  idioma['bandera']!,
                  style: const TextStyle(fontSize: 32),
                ),
                title: Text(
                  idioma['nombre']!,
                  style: TextStyle(
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? primaryColor : textColor,
                  ),
                ),
                trailing: isSelected ? Icon(Icons.check_circle, color: primaryColor) : null,
                onTap: () {
                  setState(() {
                    _idiomaSeleccionado = idioma['nombre']!;
                  });

                  // Cambiar el idioma realmente
                  Provider.of<LanguageProvider>(context, listen: false)
                      .setLocale(idioma['codigo']!);

                  final loc = AppLocalizations(Locale(idioma['codigo']!));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${loc.translate('language_changed')} ${idioma['nombre']}'),
                      backgroundColor: successColor,
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
              ),
            );
          }),
        ],
      ),
    );
  }
}

// ==========================================
// PANTALLA DE CONFIGURACIÓN DE TEMA
// ==========================================
class ThemeSettingsScreen extends StatefulWidget {
  const ThemeSettingsScreen({super.key});

  @override
  State<ThemeSettingsScreen> createState() => _ThemeSettingsScreenState();
}

class _ThemeSettingsScreenState extends State<ThemeSettingsScreen> {
  String _temaSeleccionado = 'Claro';

  final List<Map<String, dynamic>> _temas = [
    {'nombre': 'Claro', 'icono': Icons.light_mode, 'color': Colors.orange.shade300},
    {'nombre': 'Oscuro', 'icono': Icons.dark_mode, 'color': Colors.indigo.shade700},
    {'nombre': 'Sistema', 'icono': Icons.brightness_auto, 'color': Colors.grey.shade600},
  ];

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(loc.translate('theme')), centerTitle: false),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Text(
            loc.translate('app_appearance'),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor),
          ),
          const SizedBox(height: 8),
          Text(
            loc.translate('choose_app_theme'),
            style: const TextStyle(color: Colors.grey, fontSize: 14),
          ),
          const Divider(height: 30),
          ..._temas.map((tema) {
            final isSelected = _temaSeleccionado == tema['nombre'];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              elevation: isSelected ? 3 : 1,
              color: isSelected ? primaryColor.withValues(alpha: 0.1) : null,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: isSelected ? primaryColor : Colors.transparent, width: 2),
              ),
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: tema['color'].withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(tema['icono'], color: tema['color'], size: 24),
                ),
                title: Text(
                  tema['nombre'],
                  style: TextStyle(
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? primaryColor : textColor,
                  ),
                ),
                trailing: isSelected ? Icon(Icons.check_circle, color: primaryColor) : null,
                onTap: () {
                  setState(() {
                    _temaSeleccionado = tema['nombre'];
                  });
                  Provider.of<ThemeProvider>(context, listen: false).setTheme(tema['nombre']);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${loc.translate('theme_changed')} ${tema['nombre']}'),
                      backgroundColor: successColor,
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
              ),
            );
          }),
        ],
      ),
    );
  }
}

// ==========================================
// PANTALLA DE ADMINISTRAR CUENTA
// ==========================================
class ManageAccountScreen extends StatelessWidget {
  final Usuario usuario;
  const ManageAccountScreen({required this.usuario, super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(loc.translate('manage_account')), centerTitle: false),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Text(
            loc.translate('account_management'),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor),
          ),
          const SizedBox(height: 8),
          Text(
            loc.translate('manage_account_settings'),
            style: const TextStyle(color: Colors.grey, fontSize: 14),
          ),
          const Divider(height: 30),
          _ManageAccountTile(
            icon: Icons.email_outlined,
            title: loc.translate('change_email'),
            subtitle: usuario.correo ?? usuario.email ?? loc.translate('not_registered'),
            onTap: () => _showChangeEmailDialog(context),
          ),
          _ManageAccountTile(
            icon: Icons.phone_outlined,
            title: loc.translate('phone_number'),
            subtitle: usuario.telefono ?? loc.translate('not_registered'),
            onTap: () => _showChangePhoneDialog(context),
          ),
          _ManageAccountTile(
            icon: Icons.location_city_outlined,
            title: loc.translate('change_city'),
            subtitle: usuario.ciudad ?? loc.translate('not_registered'),
            onTap: () => _showChangeCityDialog(context),
          ),
          _ManageAccountTile(
            icon: Icons.lock_reset,
            title: 'Cambiar contraseña',
            subtitle: 'Actualiza tu contraseña de acceso',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChangePasswordScreen(usuario: usuario),
                ),
              );
            },
          ),
          const SizedBox(height: 30),
          Text(
            loc.translate('danger_zone'),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red),
          ),
          const Divider(height: 20),
          Card(
            elevation: 1,
            color: Colors.red.shade50,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: Colors.red.shade300),
            ),
            child: ListTile(
              leading: Icon(Icons.delete_forever, color: Colors.red.shade700),
              title: Text(
                loc.translate('delete_account'),
                style: TextStyle(color: Colors.red.shade700, fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                loc.translate('permanent_action'),
                style: const TextStyle(fontSize: 12),
              ),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => _showDeleteAccountDialog(context),
            ),
          ),
        ],
      ),
    );
  }

  void _showChangeEmailDialog(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(loc.translate('change_email')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: InputDecoration(
                labelText: loc.translate('new_email'),
                border: const OutlineInputBorder(),
                hintText: usuario.correo ?? usuario.email ?? '',
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),
            Text(
              loc.translate('verification_code_sent'),
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(loc.translate('cancel')),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(loc.translate('code_sent')),
                  backgroundColor: successColor,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
            ),
            child: Text(loc.translate('send_code')),
          ),
        ],
      ),
    );
  }

  void _showChangePhoneDialog(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(loc.translate('change_phone')),
        content: TextField(
          decoration: InputDecoration(
            labelText: loc.translate('new_number'),
            border: const OutlineInputBorder(),
            hintText: usuario.telefono ?? '3001234567',
            prefixText: '+57 ',
          ),
          keyboardType: TextInputType.phone,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(loc.translate('cancel')),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(loc.translate('number_updated')),
                  backgroundColor: successColor,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
            ),
            child: Text(loc.translate('save')),
          ),
        ],
      ),
    );
  }

  void _showChangeCityDialog(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final ciudades = [
      'Bucaramanga',
      'Bogotá',
      'Medellín',
      'Cali',
      'Barranquilla',
      'Cartagena'
    ];
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(loc.translate('change_city')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: ciudades
              .map((ciudad) => ListTile(
                    title: Text(ciudad),
                    trailing: ciudad == usuario.ciudad
                        ? Icon(Icons.check, color: primaryColor)
                        : null,
                    onTap: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${loc.translate('city_changed')} $ciudad'),
                          backgroundColor: successColor,
                        ),
                      );
                    },
                  ))
              .toList(),
        ),
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(loc.translate('delete_account_confirm')),
        content: Text(
          loc.translate('delete_warning'),
          style: const TextStyle(color: Colors.grey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(loc.translate('cancel')),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(loc.translate('contact_support')),
                  backgroundColor: Colors.orange,
                  duration: const Duration(seconds: 4),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: Text(loc.translate('delete')),
          ),
        ],
      ),
    );
  }
}

class _ManageAccountTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  const _ManageAccountTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: primaryColor, size: 24),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: subtitle != null ? Text(subtitle!, style: const TextStyle(fontSize: 13)) : null,
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }
}
