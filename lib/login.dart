import 'package:flutter/material.dart';
import 'package:proyectoappmovil/client_home.dart';
import 'constants.dart';
import '1pa.dart';
import '1pv.dart';
import 'activities.dart';
import 'help.dart';
import 'settings.dart';
import 'order_creation.dart';
import 'models.dart';
import 'app_localizations.dart';
import 'notification_service.dart';
import 'auth_service.dart';

// ------------------------------------------
// WIDGET DE AUTENTICACIÓN (LOGIN Y SIMULACIÓN DE ROLES)
// ------------------------------------------
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final AuthService _authService = AuthService();

  Usuario? _usuarioAutenticado;
  bool _isLoading = false;

  void _login() async {
    final enteredEmail = _emailController.text.trim();
    final enteredPassword = _passwordController.text.trim();

    if (enteredEmail.isEmpty || enteredPassword.isEmpty) {
      _showErrorDialog(
        'Campos vacíos',
        'Por favor ingresa email y contraseña.',
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // Llamar al backend
    final result = await _authService.login(enteredEmail, enteredPassword);

    setState(() {
      _isLoading = false;
    });

    if (result['success'] == true) {
      // Login exitoso, convertir a Usuario
      final userData = result['usuario'];
      final usuario = Usuario.fromJson(userData);

      // Solicitar permisos de notificación en segundo plano
      final notificationService = NotificationService();
      final hasPermission = await notificationService.hasPermissions();

      if (!hasPermission) {
        await notificationService.requestPermissions();
      }

      setState(() {
        _usuarioAutenticado = usuario;
      });
    } else {
      _showErrorDialog(
        'Error de inicio de sesión',
        result['error'] ?? 'Error desconocido',
      );
    }
  }

  void _showErrorDialog(String title, String content) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(content),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cerrar'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_usuarioAutenticado != null) {
      return MainNavigationScreen(usuario: _usuarioAutenticado!);
    }

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const SizedBox(height: 20),
                // Logo de la empresa
                Center(
                  child: Image.asset(
                    'images/logoinvon.png',
                    height: 120,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 40),

                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: 'Usuario o Correo',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(Icons.person_outline),
                  ),
                ),
                const SizedBox(height: 16),

                TextField(
                  controller: _passwordController,
                  decoration: InputDecoration(
                    labelText: 'Contraseña',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(Icons.lock_outline),
                  ),
                  obscureText: true,
                ),
                const SizedBox(height: 8),

                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {},
                    child: const Text('¿Olvidaste tu contraseña?'),
                  ),
                ),
                const SizedBox(height: 16),

                ElevatedButton(
                  onPressed: _isLoading ? null : _login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 5,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text(
                          'Ingresar',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                ),
                const SizedBox(height: 20),

                const Row(
                  children: [
                    Expanded(child: Divider()),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10.0),
                      child: Text('o'),
                    ),
                    Expanded(child: Divider()),
                  ],
                ),
                const SizedBox(height: 20),

                OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.public_outlined),
                  label: const Text('Continuar con Google'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.apple),
                  label: const Text('Continuar con Apple'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 30),

                TextButton(
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    final resultado = await Navigator.pushNamed(
                      context,
                      '/register',
                    );
                    if (!mounted) return;

                    if (resultado != null && resultado is Map<String, String>) {
                      setState(() {
                        _emailController.text = resultado['email'] ?? '';
                        _passwordController.text = resultado['password'] ?? '';
                      });

                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text(
                            '¡Registro exitoso! Ahora puedes iniciar sesión',
                          ),
                          backgroundColor: successColor,
                          duration: Duration(seconds: 3),
                        ),
                      );
                    }
                  },
                  child: const Text(
                    '¿No tienes una cuenta? Regístrate',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------
// PANTALLA DE NAVEGACIÓN PRINCIPAL (MainNavigationScreen)
// ------------------------------------------
class MainNavigationScreen extends StatefulWidget {
  final Usuario usuario;
  const MainNavigationScreen({required this.usuario, super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  List<BottomNavigationBarItem> _buildNavBarItems(BuildContext context) {
    final loc = AppLocalizations.of(context);

    if (widget.usuario.rol == 'admin') {
      return <BottomNavigationBarItem>[
        BottomNavigationBarItem(
          icon: const Icon(Icons.dashboard_outlined),
          label: loc?.translate('management') ?? 'Gestión',
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.add_shopping_cart_outlined),
          label: loc?.translate('create_order') ?? 'Crear Pedido',
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.help_outline),
          label: loc?.translate('help') ?? 'Ayuda',
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.settings_outlined),
          label: loc?.translate('settings') ?? 'Ajustes',
        ),
      ];
    } else if (widget.usuario.rol == 'vendedor') {
      return <BottomNavigationBarItem>[
        BottomNavigationBarItem(
          icon: const Icon(Icons.dashboard_outlined),
          label: loc?.translate('management') ?? 'Gestión',
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.add_shopping_cart_outlined),
          label: loc?.translate('create_order') ?? 'Crear Pedido',
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.help_outline),
          label: loc?.translate('help') ?? 'Ayuda',
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.settings_outlined),
          label: loc?.translate('settings') ?? 'Ajustes',
        ),
      ];
    } else {
      return <BottomNavigationBarItem>[
        BottomNavigationBarItem(
          icon: const Icon(Icons.home_outlined),
          label: loc?.translate('home') ?? 'Inicio',
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.list_alt_outlined),
          label: loc?.translate('activity') ?? 'Actividad',
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.help_outline),
          label: loc?.translate('help') ?? 'Ayuda',
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.settings_outlined),
          label: loc?.translate('settings') ?? 'Ajustes',
        ),
      ];
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> widgetOptions;
    if (widget.usuario.rol == 'admin') {
      widgetOptions = <Widget>[
        AdminSellerHomeScreen(usuario: widget.usuario),
        OrderCreationScreen(usuario: widget.usuario),
        ClientHelpScreen(usuario: widget.usuario),
        ClientSettingsScreen(usuario: widget.usuario),
      ];
    } else if (widget.usuario.rol == 'vendedor') {
      widgetOptions = <Widget>[
        SellerHomeScreen(usuario: widget.usuario),
        OrderCreationScreen(usuario: widget.usuario),
        ClientHelpScreen(usuario: widget.usuario),
        ClientSettingsScreen(usuario: widget.usuario),
      ];
    } else {
      widgetOptions = <Widget>[
        ClientHomeScreen(usuario: widget.usuario),
        ClientActivitiesScreen(usuario: widget.usuario),
        ClientHelpScreen(usuario: widget.usuario),
        ClientSettingsScreen(usuario: widget.usuario),
      ];
    }

    return Scaffold(
      body: Center(child: widgetOptions.elementAt(_selectedIndex)),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              spreadRadius: 2,
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20.0),
            topRight: Radius.circular(20.0),
          ),
          child: BottomNavigationBar(
            items: _buildNavBarItems(context),
            currentIndex: _selectedIndex,
            selectedItemColor: primaryColor,
            unselectedItemColor: Colors.grey,
            onTap: _onItemTapped,
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.white,
            showSelectedLabels: true,
            showUnselectedLabels: true,
          ),
        ),
      ),
    );
  }
}
