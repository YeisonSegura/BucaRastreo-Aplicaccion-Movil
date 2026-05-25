import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

// ============================================================================
// SERVICIO DE AUTENTICACIÓN
// Maneja login, logout, tokens JWT y estado de sesión
// ============================================================================

class AuthService {
  static const String baseUrl = 'https://api-transportadoras-1.onrender.com';
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'user_data';

  // Singleton
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  String? _token;
  Map<String, dynamic>? _userData;

  // Getters
  String? get token => _token;
  Map<String, dynamic>? get userData => _userData;
  bool get isLoggedIn => _token != null;

  // ============================================================================
  // INICIALIZAR - Cargar sesión guardada
  // ============================================================================
  Future<bool> initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _token = prefs.getString(_tokenKey);
      final userJson = prefs.getString(_userKey);

      if (_token != null && userJson != null) {
        _userData = jsonDecode(userJson);

        // Validar si el token sigue siendo válido
        final isValid = await _validateToken();
        if (!isValid) {
          // Token expirado, pero NO borramos la sesión local.
          // Mantenemos los datos del usuario para poder re-autenticar
          // y para que el FCM token siga registrado en el backend.
          print('⚠️ Token expirado pero sesión local mantenida');
          // Intentar refrescar la sesión silenciosamente
          final refreshed = await _tryRefreshToken();
          if (!refreshed) {
            // No se pudo refrescar, pero mantenemos datos locales
            // El usuario seguirá recibiendo notificaciones FCM
            // porque el token FCM está registrado en el backend
            print('⚠️ No se pudo refrescar token, sesión local mantenida');
          }
          return true; // Reportar sesión como activa para cargar la app
        }

        return true; // Hay sesión guardada y válida
      }

      return false; // No hay sesión
    } catch (e) {
      print('Error al inicializar AuthService: $e');
      return false;
    }
  }

  // ============================================================================
  // VALIDAR TOKEN - Verifica si el token aún es válido
  // ============================================================================
  Future<bool> _validateToken() async {
    if (_token == null) return false;

    try {
      // Hacer una petición simple al backend para validar el token
      final response = await http
          .get(Uri.parse('$baseUrl/api/usuarios/me'), headers: getAuthHeaders())
          .timeout(const Duration(seconds: 10));

      // Si el token es válido, el servidor responde 200
      if (response.statusCode == 200) {
        // Actualizar datos del usuario si el servidor devuelve info
        try {
          final data = jsonDecode(response.body);
          if (data['usuario'] != null) {
            _userData = data['usuario'];
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString(_userKey, jsonEncode(_userData));
          }
        } catch (_) {}
        return true;
      }

      // Si es 401 o 403, el token no es válido
      return false;
    } catch (e) {
      // Si hay error de conexión (servidor dormido de Render, sin internet, etc.)
      // asumimos que el token podría ser válido
      print('Error al validar token: $e');
      return true; // Permitir uso offline
    }
  }

  // ============================================================================
  // REFRESCAR TOKEN - Intenta obtener un nuevo token sin pedir credenciales
  // ============================================================================
  Future<bool> _tryRefreshToken() async {
    if (_token == null || _userData == null) return false;

    try {
      // Intentar refrescar el token usando el endpoint de refresh
      final response = await http
          .post(
            Uri.parse('$baseUrl/api/auth/refresh'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $_token',
            },
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['token'] != null) {
          _token = data['token'];
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(_tokenKey, _token!);
          print('✅ Token refrescado exitosamente');
          return true;
        }
      }

      // Si el endpoint de refresh no existe (404) o falla,
      // no hacemos nada — mantenemos la sesión local
      return false;
    } catch (e) {
      print('Error al refrescar token: $e');
      return false;
    }
  }

  // ============================================================================
  // RESTAURAR SESIÓN - Re-registra el token FCM al volver a abrir la app
  // ============================================================================
  Future<void> restoreSession() async {
    if (_token != null && _userData != null) {
      // Re-registrar el token FCM para asegurar que las notificaciones
      // sigan llegando después de restaurar la sesión
      await initializeFCMToken();
      print('✅ Sesión restaurada y FCM token re-registrado');
    }
  }

  // ============================================================================
  // LOGIN
  // ============================================================================
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      print('🔐 Intentando login a: $baseUrl/api/auth/login');

      final response = await http
          .post(
            Uri.parse('$baseUrl/api/auth/login'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(const Duration(seconds: 10));

      print('📡 Status Code: ${response.statusCode}');
      print(
        '📄 Response Body: ${response.body.substring(0, response.body.length > 200 ? 200 : response.body.length)}',
      );

      // Verificar si el backend está caído (503, 502, etc.)
      if (response.statusCode == 503 || response.statusCode == 502) {
        return {
          'success': false,
          'error':
              'El servidor está temporalmente fuera de servicio. Por favor espera 30 segundos e intenta de nuevo.',
        };
      }

      // Verificar si la respuesta está vacía
      if (response.body.isEmpty) {
        return {
          'success': false,
          'error':
              'El servidor retornó una respuesta vacía. Verifica tu conexión a internet.',
        };
      }

      // Verificar si la respuesta es HTML (error del servidor)
      if (response.body.trim().startsWith('<')) {
        return {
          'success': false,
          'error':
              'El servidor está teniendo problemas. Por favor intenta de nuevo en unos minutos.',
        };
      }

      // Intentar decodificar JSON
      Map<String, dynamic> data;
      try {
        data = jsonDecode(response.body);
      } catch (e) {
        print('❌ Error al decodificar JSON: $e');
        return {
          'success': false,
          'error':
              'Respuesta inválida del servidor. Por favor intenta de nuevo.',
        };
      }

      if (response.statusCode == 200 && data['success'] == true) {
        _token = data['token'];
        _userData = data['usuario'];

        // Guardar en SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_tokenKey, _token!);
        await prefs.setString(_userKey, jsonEncode(_userData));

        print('✅ Login exitoso');

        await initializeFCMToken();

        return {'success': true, 'usuario': _userData};
      } else {
        return {
          'success': false,
          'error':
              data['error'] ?? data['message'] ?? 'Credenciales incorrectas',
        };
      }
    } on TimeoutException {
      return {
        'success': false,
        'error':
            'Tiempo de espera agotado. El servidor tardó demasiado en responder. Intenta de nuevo.',
      };
    } catch (e) {
      print('❌ Error en login: $e');
      return {
        'success': false,
        'error':
            'No se pudo conectar con el servidor. Verifica tu conexión a internet.',
      };
    }
  }

  // ============================================================================
  // REGISTER
  // ============================================================================
  Future<Map<String, dynamic>> register({
    required String nombre,
    required String email,
    required String username,
    required String password,
    String? telefono,
    String? ciudad,
    String? direccion,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/api/auth/register'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'nombre': nombre,
              'email': email,
              'username': username,
              'password': password,
              'telefono': telefono,
              'ciudad': ciudad,
              'direccion': direccion,
            }),
          )
          .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      if (response.statusCode == 201 && data['success'] == true) {
        return {
          'success': true,
          'message': data['message'],
          'usuario_id': data['usuario_id'],
        };
      } else {
        return {
          'success': false,
          'error': data['error'] ?? 'Error al registrar',
        };
      }
    } catch (e) {
      return {'success': false, 'error': 'Error de conexión: ${e.toString()}'};
    }
  }

  // Alias para compatibilidad con register.dart
  Future<Map<String, dynamic>> registrar({
    required String email,
    required String password,
    required String nombres,
    required String numeroDocumento,
    required String ciudad,
    String? telefono,
  }) async {
    return register(
      nombre: nombres,
      email: email,
      username: email.split('@')[0],
      password: password,
      telefono: telefono,
      ciudad: ciudad,
      direccion: null,
    );
  }

  // ============================================================================
  // LOGOUT - Limpiar sesión y desregistrar token FCM del backend
  // ============================================================================
  Future<void> logout() async {
    try {
      // Primero, limpiar el token FCM del backend para que este dispositivo
      // ya NO reciba notificaciones de esta cuenta
      if (_token != null && _userData != null) {
        try {
          await http
              .put(
                Uri.parse('$baseUrl/api/usuarios/${_userData!['id']}/fcm-token'),
                headers: {
                  'Content-Type': 'application/json',
                  'Authorization': 'Bearer $_token',
                },
                body: jsonEncode({'token_fcm': 'LOGGED_OUT'}),
              )
              .timeout(const Duration(seconds: 5));
          print('✅ Token FCM desregistrado del backend');
        } catch (e) {
          // Si falla (sin conexión), no bloquear el logout
          print('⚠️ No se pudo limpiar token FCM del backend: $e');
        }
      }

      // Luego, limpiar datos locales
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tokenKey);
      await prefs.remove(_userKey);

      _token = null;
      _userData = null;
    } catch (e) {
      print('Error al cerrar sesión: $e');
    }
  }
  // ============================================================================
  // INICIALIZAR TOKEN FCM - Obtener token del dispositivo y enviarlo al backend
  // ============================================================================
  Future<void> initializeFCMToken() async {
    try {
      final messaging = FirebaseMessaging.instance;

      // Solicitar permiso al usuario
      NotificationSettings settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional) {
        
        // Obtener el token FCM del dispositivo
        String? fcmToken = await messaging.getToken();

        if (fcmToken != null) {
          print('📱 Token FCM obtenido: $fcmToken');
          await updateFCMToken(fcmToken);
        }

        // Refrescar token automáticamente si cambia
        messaging.onTokenRefresh.listen((newToken) {
          print('🔄 Token FCM refrescado');
          updateFCMToken(newToken);
        });
      } else {
        print('⚠️ Permiso de notificaciones denegado');
      }
    } catch (e) {
      print('Error al inicializar FCM token: $e');
    }
  }
  // ============================================================================
  // ACTUALIZAR TOKEN FCM (para notificaciones push)
  // ============================================================================
  Future<void> updateFCMToken(String fcmToken) async {
    if (_token == null || _userData == null) return;

    try {
      final response = await http
          .put(
            Uri.parse('$baseUrl/api/usuarios/${_userData!['id']}/fcm-token'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $_token',
            },
            body: jsonEncode({'token_fcm': fcmToken}),
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        print('✅ Token FCM actualizado correctamente');
      }
    } catch (e) {
      print('Error al actualizar token FCM: $e');
    }
  }

  // ============================================================================
  // MÉTODO AUXILIAR - Headers con autenticación
  // ============================================================================
  Map<String, String> getAuthHeaders() {
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $_token',
    };
  }

  // Método para obtener el token
  Future<String?> getToken() async {
    if (_token != null) return _token;

    // Intentar cargar desde SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(_tokenKey);
    return _token;
  }

  // ============================================================================
  // VERIFICAR SI EL TOKEN ES VÁLIDO (opcional)
  // ============================================================================
  Future<bool> validateToken() async {
    if (_token == null) return false;

    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/api/usuarios/${_userData!['id']}'),
            headers: getAuthHeaders(),
          )
          .timeout(const Duration(seconds: 5));

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // ============================================================================
  // GETTERS ÚTILES
  // ============================================================================
  int? get userId => _userData?['id'];
  String? get userEmail => _userData?['email'];
  String? get userName => _userData?['nombre'];
  String? get userRole => _userData?['rol'];
}
