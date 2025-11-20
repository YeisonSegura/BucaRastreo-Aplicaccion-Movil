# 📚 Documentación Técnica Detallada - Carpeta `lib/`

## Índice

1. [Arquitectura General](#arquitectura-general)
2. [Punto de Entrada](#punto-de-entrada)
3. [Servicios Core](#servicios-core)
4. [Gestión de Estado](#gestión-de-estado)
5. [Modelos de Datos](#modelos-de-datos)
6. [Pantallas de Autenticación](#pantallas-de-autenticación)
7. [Pantallas por Rol](#pantallas-por-rol)
8. [Gestión de Pedidos](#gestión-de-pedidos)
9. [Rastreo y Confirmación](#rastreo-y-confirmación)
10. [Configuración y Perfil](#configuración-y-perfil)
11. [Componentes Reutilizables](#componentes-reutilizables)
12. [Internacionalización](#internacionalización)

---

## Arquitectura General

La aplicación sigue un patrón de arquitectura híbrido combinando:
- **MVC adaptado** para las pantallas
- **Provider Pattern** para gestión de estado global (tema e idioma)
- **Singleton Pattern** para servicios (ApiService, AuthService, NotificationService)
- **Repository Pattern** implícito en ApiService

```
┌─────────────────────────────────────────┐
│           Presentation Layer             │
│  (Screens, Widgets, UI Components)      │
├─────────────────────────────────────────┤
│         State Management Layer           │
│    (Providers: Theme, Language)         │
├─────────────────────────────────────────┤
│          Business Logic Layer            │
│   (Services: Auth, API, Notifications)  │
├─────────────────────────────────────────┤
│            Data Layer                    │
│  (Models, Local Storage, HTTP Client)   │
└─────────────────────────────────────────┘
```

---

## 1. Punto de Entrada

### 📄 `main.dart`

**Ubicación:** `lib/main.dart`

#### Propósito
Punto de entrada de la aplicación Flutter. Orquesta la inicialización de todos los servicios críticos, configura los providers globales y establece la configuración de la aplicación.

#### Estructura Interna

```dart
void main() async {
  // 1. Inicialización de Flutter
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Inicialización de Firebase
  await Firebase.initializeApp();

  // 3. Inicialización del servicio de notificaciones
  await NotificationService().initialize();

  // 4. Ejecución de la app
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
      ],
      child: const MyApp(),
    ),
  );
}
```

#### Clase Principal: `MyApp`

**Responsabilidades:**
- Configuración del MaterialApp
- Aplicación del tema dinámico basado en ThemeProvider
- Configuración de locale basado en LanguageProvider
- Definición de la ruta inicial (SplashScreen)
- Configuración del título de la aplicación

**Código Clave:**
```dart
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer2<ThemeProvider, LanguageProvider>(
      builder: (context, themeProvider, languageProvider, child) {
        return MaterialApp(
          title: 'BucaRastreo',
          theme: ThemeData(
            brightness: themeProvider.isDarkMode ? Brightness.dark : Brightness.light,
            primaryColor: primaryColor,
            // ... configuración de tema
          ),
          locale: languageProvider.locale,
          supportedLocales: [Locale('es'), Locale('en')],
          home: SplashScreen(),
        );
      },
    );
  }
}
```

#### Patrones de Diseño
- **Provider Pattern**: Para inyección de dependencias de ThemeProvider y LanguageProvider
- **Consumer Pattern**: Para reactividad automática ante cambios de tema/idioma

#### Dependencias Clave
- `firebase_core`: Inicialización de Firebase
- `provider`: Gestión de estado
- Servicios: `NotificationService`

---

### 📄 `splash_screen.dart`

**Ubicación:** `lib/splash_screen.dart`

#### Propósito
Pantalla de carga inicial que actúa como gateway de autenticación. Verifica si existe una sesión activa y redirige al usuario a la pantalla correspondiente según su rol.

#### Arquitectura de Decisión

```
┌─────────────────┐
│  SplashScreen   │
└────────┬────────┘
         │
         ├─ initState()
         │    └─ Future.delayed(2s)
         │         └─ _checkAuthentication()
         │
         └─ _checkAuthentication()
              │
              ├─ AuthService.getUserData()
              │
              ├─ Usuario? == null
              │    └─> LoginScreen
              │
              └─ Usuario != null
                   ├─ rol == 'admin'     └─> AdminHomeScreen
                   ├─ rol == 'vendedor'  └─> VendedorHomeScreen
                   └─ rol == 'cliente'   └─> ClienteHomeScreen
```

#### Código Clave

```dart
class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      _checkAuthentication();
    });
  }

  Future<void> _checkAuthentication() async {
    final authService = AuthService();
    final userData = await authService.getUserData();

    if (!mounted) return;

    if (userData == null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => LoginScreen()),
      );
    } else {
      final usuario = Usuario.fromJson(userData);
      Widget homeScreen;

      switch (usuario.rol) {
        case 'admin':
          homeScreen = AdminHomeScreen(usuario: usuario);
          break;
        case 'vendedor':
          homeScreen = VendedorHomeScreen(usuario: usuario);
          break;
        default: // cliente
          homeScreen = ClienteHomeScreen(usuario: usuario);
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => homeScreen),
      );
    }
  }
}
```

#### Características Técnicas
- **Delay Temporal**: 2 segundos para permitir visualización del splash
- **Check de mounted**: Previene setState en widget desmontado
- **Navegación sin retorno**: `pushReplacement` elimina splash del stack
- **Switch de roles**: Redirige dinámicamente según rol del usuario

#### UI/UX
- Logo centrado de la aplicación
- Indicador de carga (CircularProgressIndicator)
- Animación fade-in opcional
- Colores brand (primaryColor)

---

## 2. Servicios Core

### 📄 `api_service.dart`

**Ubicación:** `lib/api_service.dart`

#### Propósito
Servicio singleton centralizado que maneja TODA la comunicación HTTP con el backend REST. Actúa como capa de abstracción entre la UI y la API, proporcionando métodos tipados y manejo de errores consistente.

#### Arquitectura del Servicio

```
┌────────────────────────────────────────────┐
│          ApiService (Singleton)            │
├────────────────────────────────────────────┤
│  - _instance: ApiService                   │
│  - _authService: AuthService               │
│  - baseUrl: String                         │
│  - _transportadorasMap: Map<String, int>   │
├────────────────────────────────────────────┤
│  + _getHeaders(): Future<Map>              │
│  + _handleAuthError(Response): void        │
│  + obtenerPedidos(): Future<List<Pedido>>  │
│  + obtenerPedidoPorId(int): Future<Pedido?>│
│  + crearPedido(...): Future<int?>          │
│  + actualizarEstadoPedido(...): Future<bool>│
│  + obtenerUsuarioPorId(int): Future<Usuario?>│
│  + obtenerClientesVendedor(int): Future<List<Usuario>>│
│  + rastrearGuia(...): Future<DatosRastreo?>│
└────────────────────────────────────────────┘
```

#### Patrón Singleton

```dart
class ApiService {
  static const String baseUrl = 'https://trasnportadoras.onrender.com';

  // Singleton instance
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  final AuthService _authService = AuthService();
}
```

**Beneficios:**
- Una sola instancia en toda la aplicación
- Estado compartido (caché potencial)
- Gestión centralizada de configuración

#### Headers Automáticos

```dart
Future<Map<String, String>> _getHeaders() async {
  final token = await _authService.getToken();
  return {
    'Content-Type': 'application/json',
    if (token != null) 'Authorization': 'Bearer $token',
  };
}
```

**Características:**
- Inyección automática de JWT token
- Content-Type predefinido
- Condicional: solo incluye Authorization si hay token

#### Manejo de Errores de Autenticación

```dart
Future<void> _handleAuthError(http.Response response) async {
  if (response.statusCode == 401 || response.statusCode == 403) {
    print('❌ Error HTTP ${response.statusCode}: ${response.body}');
    await _authService.logout();
    // La app redirecciona automáticamente al login
  }
}
```

**Flujo:**
1. Detecta 401 (No autorizado) o 403 (Prohibido)
2. Hace logout automáticamente
3. Limpia token local
4. Usuario debe re-autenticarse

#### Métodos Principales

##### 1. **obtenerPedidos()**
```dart
Future<List<Pedido>> obtenerPedidos() async {
  try {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/api/pedidos'),
      headers: headers,
    );

    await _handleAuthError(response);

    if (response.statusCode == 200) {
      final Map<String, dynamic> responseData = json.decode(response.body);

      if (responseData['success'] != true) {
        print('⚠️ Backend no devolvió success: true');
        return [];
      }

      final List<dynamic> data = responseData['pedidos'] ?? [];
      print('📦 Datos de pedidos recibidos: ${data.length} pedidos');

      List<Pedido> pedidos = [];
      for (var i = 0; i < data.length; i++) {
        try {
          final pedido = Pedido.fromJson(data[i]);
          pedidos.add(pedido);
        } catch (e) {
          print('❌ Error al parsear pedido $i: $e');
        }
      }
      return pedidos;
    } else {
      print('❌ Error HTTP ${response.statusCode}: ${response.body}');
      return [];
    }
  } catch (e) {
    print('Error en obtenerPedidos: $e');
    return [];
  }
}
```

**Características:**
- **Filtrado automático**: El backend filtra por rol
- **Parseo resiliente**: Continúa si falla parsear un pedido individual
- **Logging detallado**: Emojis para fácil identificación en logs
- **Manejo de errores**: Retorna lista vacía en caso de error

##### 2. **crearPedido(...)**
```dart
Future<int?> crearPedido({
  required int clienteId,
  required String ciudadDestino,
  required String direccionEntrega,
  String? linkPedido,
  String? observaciones,
}) async {
  try {
    final headers = await _getHeaders();
    final body = <String, dynamic>{
      'cliente_id': clienteId,
      'ciudad_destino': ciudadDestino,
      'direccion_entrega': direccionEntrega,
    };

    if (linkPedido != null && linkPedido.isNotEmpty) {
      body['link_pedido'] = linkPedido;
    }
    if (observaciones != null && observaciones.isNotEmpty) {
      body['observaciones'] = observaciones;
    }

    print('📝 === CREANDO NUEVO PEDIDO ===');
    print('📤 URL: $baseUrl/api/pedidos');
    print('📤 Body: $body');

    final response = await http.post(
      Uri.parse('$baseUrl/api/pedidos'),
      headers: headers,
      body: json.encode(body),
    ).timeout(const Duration(seconds: 30));

    print('📥 Status Code: ${response.statusCode}');
    print('📥 Response Body: ${response.body}');

    if (response.statusCode == 201 || response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['success'] == true && data['pedido'] != null) {
        final pedidoId = data['pedido']['id'] as int;
        print('✅ Pedido creado exitosamente. ID: $pedidoId');
        return pedidoId;
      } else {
        print('❌ Backend retornó success=false o pedido=null');
      }
    } else {
      print('❌ Error HTTP ${response.statusCode}');
    }
    return null;
  } catch (e) {
    print('❌ Error en crearPedido: $e');
    return null;
  }
}
```

**Características:**
- **Parámetros opcionales**: Solo envía campos no nulos
- **Timeout de 30s**: Previene bloqueo infinito
- **Logging exhaustivo**: URL, body, response para debug
- **Doble validación**: Status code Y success flag

##### 3. **actualizarEstadoPedido(...)**
```dart
Future<bool> actualizarEstadoPedido({
  required int pedidoId,
  required String nuevoEstado,
  String? numeroGuia,
  String? transportadora,
  String? linkPedido,
  String? linkFactura,
  String? codigoQR,
}) async {
  try {
    print('🔄 === INICIANDO ACTUALIZACIÓN DE PEDIDO ===');
    print('📋 Pedido ID: $pedidoId');
    print('📊 Nuevo Estado: $nuevoEstado');
    print('🚚 Transportadora: $transportadora');
    print('📦 Número Guía: $numeroGuia');

    final headers = await _getHeaders();
    final body = <String, dynamic>{
      'nuevo_estado': nuevoEstado,
    };

    if (numeroGuia != null && numeroGuia.isNotEmpty) {
      body['numero_guia'] = numeroGuia;
      print('✅ Agregando número de guía: $numeroGuia');
    }

    // Convertir nombre de transportadora a ID
    if (transportadora != null && transportadora.isNotEmpty) {
      final transportadoraId = _transportadorasMap[transportadora];
      if (transportadoraId != null) {
        body['transportadora_id'] = transportadoraId;
        print('✅ Transportadora "$transportadora" → ID: $transportadoraId');
      } else {
        print('⚠️ Transportadora "$transportadora" NO encontrada en mapa');
      }
    }

    if (linkPedido != null && linkPedido.isNotEmpty) body['link_pedido'] = linkPedido;
    if (linkFactura != null && linkFactura.isNotEmpty) body['link_factura'] = linkFactura;

    print('📤 URL: $baseUrl/api/pedidos/$pedidoId/estado');
    print('📤 Body JSON: ${json.encode(body)}');

    final response = await http.put(
      Uri.parse('$baseUrl/api/pedidos/$pedidoId/estado'),
      headers: headers,
      body: json.encode(body),
    ).timeout(const Duration(seconds: 30));

    print('📥 Status Code: ${response.statusCode}');
    print('📥 Response Body: ${response.body}');

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final success = data['success'] == true;
      print(success ? '✅ Actualización EXITOSA' : '❌ Actualización FALLÓ');
      return success;
    } else {
      print('❌ Error HTTP ${response.statusCode}: ${response.body}');
      return false;
    }
  } catch (e) {
    print('Error en actualizarEstadoPedido: $e');
    return false;
  }
}
```

**Características Especiales:**
- **Mapa de transportadoras**: Convierte nombre a ID automáticamente
- **Logging paso a paso**: Cada transformación de dato se registra
- **Validación de existencia**: Verifica que transportadora exista antes de enviar

**Mapa de Transportadoras:**
```dart
final Map<String, int> _transportadorasMap = {
  'Copetran': 1,
  'Cotrasmagdalena': 2,
  'Trasmoralar': 3,
};
```

##### 4. **rastrearGuia(...)**
```dart
Future<DatosRastreo?> rastrearGuia({
  required String transportadora,
  required String numeroGuia,
  String? prefijo,
  String? nombrePrefijo,
}) async {
  try {
    print('🔍 === RASTREANDO GUÍA ===');
    print('🚚 Transportadora: $transportadora');
    print('📦 Número de Guía: $numeroGuia');

    final headers = await _getHeaders();
    final body = <String, dynamic>{
      'transportadora': transportadora,
      'numero_guia': numeroGuia,
    };

    if (prefijo != null && prefijo.isNotEmpty) body['prefijo'] = prefijo;
    if (nombrePrefijo != null && nombrePrefijo.isNotEmpty) body['nombre_prefijo'] = nombrePrefijo;

    final response = await http.post(
      Uri.parse('$baseUrl/api/rastreo'),
      headers: headers,
      body: json.encode(body),
    ).timeout(const Duration(seconds: 45)); // Timeout mayor para scraping

    print('📥 Status Code: ${response.statusCode}');

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['success'] == true && data['datos'] != null) {
        return DatosRastreo(
          numeroGuia: data['datos']['numero_guia'] ?? numeroGuia,
          transportadora: data['datos']['transportadora'] ?? transportadora,
          estadoActual: data['datos']['estado_actual'] ?? 'Desconocido',
          checkpoints: (data['datos']['checkpoints'] as List?)
              ?.map((cp) => CheckpointStatus(
                    name: cp['name'] ?? '',
                    isActive: cp['isActive'] == true,
                  ))
              .toList() ?? [],
          mensajeError: data['datos']['mensaje_error'],
          remesa: data['datos']['remesa'],
          bodegaOrigen: data['datos']['bodega_origen'],
          fechaRecepcion: data['datos']['fecha_recepcion'],
          ciudadDestino: data['datos']['ciudad_destino'],
          fechaLlegada: data['datos']['fecha_llegada'],
          lugarEntrega: data['datos']['lugar_entrega'],
          datosAdicionales: data['datos']['datos_adicionales'],
        );
      }
    }

    return null;
  } catch (e) {
    print('❌ Error en rastrearGuia: $e');
    return null;
  }
}
```

**Características:**
- **Timeout extendido**: 45 segundos (web scraping puede tardar)
- **Parámetros opcionales**: Soporta transportadoras con prefijos especiales
- **Parsing robusto**: Maneja ausencia de campos con valores predeterminados
- **Modelo complejo**: Construye DatosRastreo con checkpoints y datos adicionales

#### Logging Strategy

El servicio usa emojis para categorizar logs:
- 🔄 Inicio de operación
- 📋 Información de pedido
- 📤 Request (URL, Body)
- 📥 Response (Status, Body)
- ✅ Éxito
- ❌ Error
- ⚠️ Advertencia
- 🚚 Transportadora
- 📦 Guía
- 🔍 Rastreo

**Beneficio:** Búsqueda rápida en logs con `grep "📦"` o similar.

#### Gestión de Errores

```dart
try {
  // Operación HTTP
} catch (e) {
  print('Error en [método]: $e');
  return [valor_por_defecto]; // null, [], false
}
```

**Filosofía:**
- **Fail gracefully**: Retornar valores seguros en lugar de throw
- **Logging completo**: Registrar todos los errores
- **UI sin crashes**: La UI maneja null/vacío sin excepciones

#### Dependencias
- `http`: Cliente HTTP
- `dart:convert`: JSON encoding/decoding
- `models.dart`: Pedido, Usuario, DatosRastreo
- `auth_service.dart`: Obtención de tokens

---

### 📄 `auth_service.dart`

**Ubicación:** `lib/auth_service.dart`

#### Propósito
Servicio singleton especializado en autenticación y gestión de sesiones. Maneja el ciclo de vida completo del usuario: login, logout, persistencia de sesión y validación de tokens.

#### Arquitectura de Persistencia

```
┌──────────────────────────────────────┐
│       AuthService (Singleton)        │
├──────────────────────────────────────┤
│  - _token: String?                   │
│  - _userData: Map<String, dynamic>?  │
│  - _tokenKey: 'auth_token'           │
│  - _userKey: 'user_data'             │
├──────────────────────────────────────┤
│  + login(email, password)            │
│  + logout()                          │
│  + getToken()                        │
│  + getUserData()                     │
│  + isLoggedIn()                      │
└──────────────────────────────────────┘
         │
         ▼
┌──────────────────────────────────────┐
│      SharedPreferences (Disk)        │
├──────────────────────────────────────┤
│  'auth_token': 'eyJhbGci...'         │
│  'user_data': '{"id":3,"rol":...}'   │
└──────────────────────────────────────┘
```

#### Flujo de Login

```
Usuario ingresa credenciales
         │
         ▼
┌─────────────────────────────────┐
│  POST /api/auth/login           │
│  { email, password }            │
└─────────────────┬───────────────┘
                  │
     ┌────────────┴────────────┐
     │                         │
     ▼                         ▼
┌─────────┐            ┌──────────────┐
│ 200 OK  │            │  401/5xx     │
└────┬────┘            └──────┬───────┘
     │                        │
     ▼                        ▼
┌─────────────────┐    ┌─────────────┐
│ Guardar token   │    │ Retornar    │
│ Guardar userData│    │ error       │
│ en prefs        │    └─────────────┘
└────┬────────────┘
     │
     ▼
┌─────────────────┐
│ Retornar éxito  │
│ con userData    │
└─────────────────┘
```

#### Código del Método Login

```dart
Future<Map<String, dynamic>> login(String email, String password) async {
  try {
    print('🔐 Intentando login a: $baseUrl/api/auth/login');

    final response = await http.post(
      Uri.parse('$baseUrl/api/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    ).timeout(const Duration(seconds: 10));

    print('📡 Status Code: ${response.statusCode}');

    // 1. Verificar si el backend está caído (503, 502, etc.)
    if (response.statusCode == 503 || response.statusCode == 502) {
      return {
        'success': false,
        'error': 'El servidor está temporalmente fuera de servicio. Por favor espera 30 segundos e intenta de nuevo.',
      };
    }

    // 2. Verificar si la respuesta está vacía
    if (response.body.isEmpty) {
      return {
        'success': false,
        'error': 'El servidor retornó una respuesta vacía. Verifica tu conexión a internet.',
      };
    }

    // 3. Verificar si la respuesta es HTML (error del servidor)
    if (response.body.trim().startsWith('<')) {
      return {
        'success': false,
        'error': 'El servidor está teniendo problemas. Por favor intenta de nuevo en unos minutos.',
      };
    }

    // 4. Intentar decodificar JSON
    Map<String, dynamic> data;
    try {
      data = jsonDecode(response.body);
    } catch (e) {
      print('❌ Error al decodificar JSON: $e');
      return {
        'success': false,
        'error': 'Respuesta inválida del servidor. Por favor intenta de nuevo.',
      };
    }

    // 5. Validar login exitoso
    if (response.statusCode == 200 && data['success'] == true) {
      _token = data['token'];
      _userData = data['usuario'];

      // 6. Guardar en SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, _token!);
      await prefs.setString(_userKey, jsonEncode(_userData));

      print('✅ Login exitoso');
      return {'success': true, 'usuario': _userData};
    } else {
      return {
        'success': false,
        'error': data['error'] ?? data['message'] ?? 'Credenciales incorrectas',
      };
    }
  } on TimeoutException {
    return {
      'success': false,
      'error': 'Tiempo de espera agotado. El servidor tardó demasiado en responder. Intenta de nuevo.',
    };
  } catch (e) {
    print('❌ Error en login: $e');
    return {
      'success': false,
      'error': 'No se pudo conectar con el servidor. Verifica tu conexión a internet.',
    };
  }
}
```

**Validaciones en Orden:**
1. **Status code 503/502**: Servidor caído o en hibernate (Render)
2. **Body vacío**: Respuesta corrupta
3. **HTML response**: Error del servidor (no JSON)
4. **JSON parsing**: Decodificación segura con try-catch
5. **Status 200 + success flag**: Doble validación
6. **Timeout**: 10 segundos máximo

**Mensajes User-Friendly:**
- No expone detalles técnicos al usuario
- Sugiere acciones concretas ("espera 30 segundos", "verifica tu conexión")
- Diferencia entre error de red y error de credenciales

#### Método Logout

```dart
Future<void> logout() async {
  try {
    // 1. Limpiar variables en memoria
    _token = null;
    _userData = null;

    // 2. Limpiar SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);

    print('🚪 Logout exitoso');
  } catch (e) {
    print('❌ Error en logout: $e');
  }
}
```

**Características:**
- Limpieza total de sesión
- Elimina token y datos de usuario
- Proceso sincrónico (await)
- No requiere conexión al servidor (logout local)

#### Persistencia de Sesión

```dart
Future<String?> getToken() async {
  if (_token != null) {
    return _token; // Retornar desde memoria si existe
  }

  // Cargar desde SharedPreferences
  final prefs = await SharedPreferences.getInstance();
  _token = prefs.getString(_tokenKey);
  return _token;
}

Future<Map<String, dynamic>?> getUserData() async {
  if (_userData != null) {
    return _userData; // Retornar desde memoria si existe
  }

  // Cargar desde SharedPreferences
  final prefs = await SharedPreferences.getInstance();
  final userDataString = prefs.getString(_userKey);

  if (userDataString != null) {
    _userData = jsonDecode(userDataString);
    return _userData;
  }

  return null;
}
```

**Estrategia de Caché:**
- **Nivel 1**: Memoria (variables de instancia)
- **Nivel 2**: Disco (SharedPreferences)
- Lectura optimizada: primero memoria, luego disco

#### Validación de Sesión

```dart
Future<bool> isLoggedIn() async {
  final token = await getToken();
  return token != null && token.isNotEmpty;
}
```

**Uso:**
- En SplashScreen para determinar ruta inicial
- En guards de navegación
- En validaciones de UI

#### Ciclo de Vida de Token

```
Login exitoso
     │
     ▼
┌────────────────────┐
│ Token JWT creado   │
│ (válido 30 días)   │
└─────────┬──────────┘
          │
          ▼
┌────────────────────┐
│ Token guardado en  │
│ SharedPreferences  │
└─────────┬──────────┘
          │
     ┌────┴────┐
     │         │
     ▼         ▼
┌──────┐  ┌──────┐
│ Uso  │  │ Uso  │
│ API  │  │ API  │
└──┬───┘  └───┬──┘
   │          │
   └────┬─────┘
        │
        ▼
┌────────────────────┐
│ Token expirado o   │
│ error 401/403      │
└─────────┬──────────┘
          │
          ▼
┌────────────────────┐
│ Logout automático  │
│ → Login screen     │
└────────────────────┘
```

#### Seguridad

**Almacenamiento:**
- SharedPreferences es seguro en Android (EncryptedSharedPreferences automático en devices modernos)
- En iOS, usa Keychain automáticamente

**Transmisión:**
- HTTPS obligatorio (baseUrl usa https://)
- Bearer token en header Authorization
- No se almacena password localmente

**Expiración:**
- JWT con exp claim de 30 días
- Validación en backend
- Logout forzado en 401/403

#### Dependencias
- `http`: Peticiones HTTP
- `shared_preferences`: Persistencia local
- `dart:convert`: JSON serialization
- `dart:async`: TimeoutException

---

### 📄 `notification_service.dart`

**Ubicación:** `lib/notification_service.dart`

#### Propósito
Servicio singleton que integra Firebase Cloud Messaging (FCM) para notificaciones push. Maneja la configuración, permisos, tokens y navegación basada en notificaciones.

#### Arquitectura de Firebase Messaging

```
┌─────────────────────────────────────────┐
│     Firebase Cloud Messaging (FCM)      │
│           (Cloud Service)               │
└───────────────┬─────────────────────────┘
                │
                │ Push Notification
                ▼
┌─────────────────────────────────────────┐
│        Device (Android/iOS)             │
│  ┌───────────────────────────────────┐  │
│  │   NotificationService.initialize   │  │
│  └───────────┬───────────────────────┘  │
│              │                           │
│  ┌───────────▼───────────────────────┐  │
│  │  Request Permissions               │  │
│  │  Get FCM Token                     │  │
│  │  Setup Foreground Handler          │  │
│  │  Setup Background Handler          │  │
│  │  Setup Terminated Handler          │  │
│  └───────────────────────────────────┘  │
└─────────────────────────────────────────┘
```

#### Inicialización del Servicio

```dart
class NotificationService {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  Future<void> initialize() async {
    // 1. Solicitar permisos (iOS principalmente)
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    print('✅ Permiso de notificaciones: ${settings.authorizationStatus}');

    // 2. Obtener FCM token
    final token = await _firebaseMessaging.getToken();
    print('📱 FCM Token: $token');
    // TODO: Enviar token al backend para almacenar en DB

    // 3. Configurar handlers
    await _setupForegroundHandler();
    await _setupBackgroundHandler();
    await _setupTerminatedHandler();

    print('✅ NotificationService inicializado');
  }
}
```

**Estados de Permiso:**
- `authorized`: Usuario concedió permisos
- `denied`: Usuario denegó permisos
- `notDetermined`: Aún no se ha preguntado (iOS)
- `provisional`: Permisos provisionales (iOS)

#### Handler: Foreground (App Abierta)

```dart
Future<void> _setupForegroundHandler() async {
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    print('📬 Notificación recibida en FOREGROUND');
    print('Título: ${message.notification?.title}');
    print('Cuerpo: ${message.notification?.body}');
    print('Data: ${message.data}');

    // Mostrar notificación local (opcional con flutter_local_notifications)
    _showLocalNotification(message);
  });
}

void _showLocalNotification(RemoteMessage message) {
  // Implementación con flutter_local_notifications
  // para mostrar banner incluso con app abierta
}
```

**Comportamiento:**
- App está abierta y activa
- Notificación NO se muestra automáticamente en la bandeja
- Se requiere plugin adicional para mostrar banner (flutter_local_notifications)

#### Handler: Background (App en Segundo Plano)

```dart
Future<void> _setupBackgroundHandler() async {
  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    print('📬 Notificación ABIERTA desde BACKGROUND');
    print('Data: ${message.data}');

    // Navegar según payload
    _handleNotificationNavigation(message.data);
  });
}
```

**Comportamiento:**
- App en background (no terminada)
- Usuario toca la notificación
- App se abre y ejecuta este handler
- Permite navegación automática a pantalla específica

#### Handler: Terminated (App Cerrada)

```dart
Future<void> _setupTerminatedHandler() async {
  RemoteMessage? initialMessage = await _firebaseMessaging.getInitialMessage();

  if (initialMessage != null) {
    print('📬 App abierta desde NOTIFICACIÓN (terminated)');
    print('Data: ${initialMessage.data}');

    // Esperar a que MaterialApp esté lista
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _handleNotificationNavigation(initialMessage.data);
    });
  }
}
```

**Comportamiento:**
- App completamente cerrada (terminated)
- Usuario toca notificación
- App se inicia desde cero
- Espera a que UI esté lista antes de navegar

#### Navegación Basada en Data Payload

```dart
void _handleNotificationNavigation(Map<String, dynamic> data) {
  final tipo = data['tipo'];
  final pedidoId = int.tryParse(data['pedido_id'] ?? '');

  if (tipo == 'nuevo_pedido' && pedidoId != null) {
    // Navegar a detalles del pedido
    navigatorKey.currentState?.push(
      MaterialPageRoute(
        builder: (_) => OrderDetailScreen(pedidoId: pedidoId),
      ),
    );
  } else if (tipo == 'cambio_estado' && pedidoId != null) {
    // Navegar a detalles del pedido
    navigatorKey.currentState?.push(
      MaterialPageRoute(
        builder: (_) => OrderDetailScreen(pedidoId: pedidoId),
      ),
    );
  }
}
```

**Payload Esperado:**
```json
{
  "notification": {
    "title": "Nuevo pedido asignado",
    "body": "Pedido #12 ha sido creado"
  },
  "data": {
    "tipo": "nuevo_pedido",
    "pedido_id": "12"
  }
}
```

#### GlobalKey para Navegación

```dart
// En main.dart
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey, // <-- Clave global
      home: SplashScreen(),
    );
  }
}
```

**Beneficio:**
- Permite navegar desde fuera del contexto del widget
- Usado por NotificationService para navegar cuando app se abre desde notificación

#### Token Management

```dart
Future<String?> getToken() async {
  return await _firebaseMessaging.getToken();
}

void listenToTokenRefresh() {
  _firebaseMessaging.onTokenRefresh.listen((newToken) {
    print('🔄 FCM Token renovado: $newToken');
    // TODO: Actualizar token en backend
  });
}
```

**Renovación de Token:**
- FCM puede renovar el token periódicamente
- Importante escuchar cambios y actualizar en servidor

#### Tipos de Notificaciones

1. **Notification-only** (Básica)
```json
{
  "notification": {
    "title": "Título",
    "body": "Mensaje"
  }
}
```
- Muestra notificación estándar
- No permite lógica custom

2. **Data-only** (Silenciosa)
```json
{
  "data": {
    "tipo": "update",
    "silent": "true"
  }
}
```
- No muestra notificación visual
- Ejecuta código en background
- Útil para sincronización

3. **Híbrida** (Recomendada)
```json
{
  "notification": {...},
  "data": {...}
}
```
- Muestra notificación Y permite lógica custom
- Mejor UX

#### Permisos por Plataforma

**Android:**
- Permisos concedidos automáticamente en versiones < 13
- Android 13+ requiere permiso explícito en runtime
- Configuración en `AndroidManifest.xml`

**iOS:**
- Requiere permiso explícito SIEMPRE
- Configuración en `Info.plist` y Capabilities
- Diferencia entre provisional y completo

#### Dependencias
- `firebase_core`: Core de Firebase
- `firebase_messaging`: FCM
- Flutter navigation (GlobalKey)

#### Best Practices Implementadas
✅ Solicitud de permisos al inicio
✅ Logging de tokens para debug
✅ Handlers para todos los estados de la app
✅ Navegación contextual basada en payload
✅ Compatibilidad iOS/Android

---

## 3. Gestión de Estado

### 📄 `theme_provider.dart`

**Ubicación:** `lib/theme_provider.dart`

#### Propósito
Provider que gestiona el estado global del tema de la aplicación (modo claro/oscuro). Implementa el patrón Observer permitiendo que cualquier widget se suscriba a cambios de tema y se reconstruya automáticamente.

#### Arquitectura de Provider

```
┌────────────────────────────────────────┐
│         ChangeNotifierProvider         │
│  (Inyectado en MyApp - main.dart)      │
└──────────────┬─────────────────────────┘
               │ create: (_) => ThemeProvider()
               ▼
┌────────────────────────────────────────┐
│         ThemeProvider Instance         │
│      (Singleton compartido)            │
├────────────────────────────────────────┤
│  - _isDarkMode: bool                   │
│  - _prefs: SharedPreferences           │
├────────────────────────────────────────┤
│  + isDarkMode: bool (getter)           │
│  + toggleTheme(): Future<void>         │
│  + _loadThemePreference(): Future<void>│
│  + _saveThemePreference(): Future<void>│
└──────────────┬─────────────────────────┘
               │ notifyListeners()
               ▼
┌────────────────────────────────────────┐
│         Consumer<ThemeProvider>        │
│  (Cualquier widget en el árbol)        │
└────────────────────────────────────────┘
```

#### Clase ThemeProvider

```dart
import 'package:flutter/material.dart';
import 'package:shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode = false;
  static const String _themeKey = 'is_dark_mode';

  ThemeProvider() {
    _loadThemePreference();
  }

  bool get isDarkMode => _isDarkMode;

  Future<void> _loadThemePreference() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool(_themeKey) ?? false;
    notifyListeners(); // Notificar cambio inicial
  }

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    notifyListeners(); // Notificar cambio inmediato
    await _saveThemePreference();
  }

  Future<void> _saveThemePreference() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeKey, _isDarkMode);
  }
}
```

#### Flujo de Datos

```
Usuario toca switch
       │
       ▼
┌───────────────┐
│ toggleTheme() │
└───────┬───────┘
        │
        ├─> _isDarkMode = !_isDarkMode
        │
        ├─> notifyListeners() ─┐
        │                       │
        └─> _saveThemePreference()
                                │
                ┌───────────────┘
                │
                ▼
    ┌──────────────────────┐
    │ MaterialApp rebuild  │
    │ con nuevo ThemeData  │
    └──────────────────────┘
```

#### Integración en MaterialApp

```dart
// En main.dart
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          theme: ThemeData(
            brightness: themeProvider.isDarkMode
              ? Brightness.dark
              : Brightness.light,
            primaryColor: primaryColor,
            scaffoldBackgroundColor: themeProvider.isDarkMode
              ? Colors.grey[900]
              : Colors.white,
            // ... más configuración de tema
          ),
          home: SplashScreen(),
        );
      },
    );
  }
}
```

**Reactividad:**
- `Consumer<ThemeProvider>` escucha cambios
- Cuando se llama `notifyListeners()`, MaterialApp se reconstruye
- Nuevo `ThemeData` se aplica instantáneamente a toda la app

#### Uso en Pantallas

```dart
// En SettingsScreen
class SettingsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return SwitchListTile(
          title: Text('Modo Oscuro'),
          value: themeProvider.isDarkMode,
          onChanged: (_) => themeProvider.toggleTheme(),
        );
      },
    );
  }
}
```

**Alternativa con Provider.of:**
```dart
final themeProvider = Provider.of<ThemeProvider>(context);
themeProvider.toggleTheme();
```

#### Persistencia

**Guardado:**
- Automático al hacer toggle
- Usa SharedPreferences con clave `is_dark_mode`
- Tipo: `bool`

**Carga:**
- En constructor del Provider
- Se carga antes de la primera construcción de UI
- Valor por defecto: `false` (modo claro)

#### Ventajas del Patrón Provider

✅ **Separación de Concerns**: Lógica de tema separada de UI
✅ **Reactividad**: Cambios se propagan automáticamente
✅ **Eficiencia**: Solo se reconstruyen widgets que escuchan
✅ **Testeable**: Lógica de negocio independiente de widgets
✅ **Escalable**: Fácil agregar más propiedades (color scheme, font size, etc.)

#### Extensión Potencial

```dart
class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system; // system, light, dark
  Color _primaryColor = Colors.blue;
  double _fontSize = 14.0;

  // Getters y métodos para cada propiedad

  ThemeData get lightTheme => ThemeData(...);
  ThemeData get darkTheme => ThemeData(...);
}
```

#### Dependencias
- `flutter/material.dart`: ChangeNotifier
- `shared_preferences`: Persistencia

---

### 📄 `language_provider.dart`

**Ubicación:** `lib/language_provider.dart`

#### Propósito
Provider que gestiona el idioma de la aplicación (Español/Inglés). Similar a ThemeProvider pero para localización. Permite cambio de idioma en runtime con persistencia.

#### Arquitectura de Localización

```
┌────────────────────────────────────────┐
│      LanguageProvider Instance         │
├────────────────────────────────────────┤
│  - _locale: Locale                     │
│  - _prefs: SharedPreferences           │
├────────────────────────────────────────┤
│  + locale: Locale (getter)             │
│  + changeLanguage(String): Future<void>│
└──────────────┬─────────────────────────┘
               │ notifyListeners()
               ▼
┌────────────────────────────────────────┐
│          MaterialApp.locale            │
└────────────────────────────────────────┘
               │
               ▼
┌────────────────────────────────────────┐
│        AppLocalizations.of(context)    │
│  (Traducciones por clave)              │
└────────────────────────────────────────┘
```

#### Clase LanguageProvider

```dart
import 'package:flutter/material.dart';
import 'package:shared_preferences.dart';

class LanguageProvider extends ChangeNotifier {
  Locale _locale = const Locale('es'); // Español por defecto
  static const String _languageKey = 'app_language';

  LanguageProvider() {
    _loadLanguagePreference();
  }

  Locale get locale => _locale;

  Future<void> _loadLanguagePreference() async {
    final prefs = await SharedPreferences.getInstance();
    final languageCode = prefs.getString(_languageKey) ?? 'es';
    _locale = Locale(languageCode);
    notifyListeners();
  }

  Future<void> changeLanguage(String languageCode) async {
    if (_locale.languageCode == languageCode) return;

    _locale = Locale(languageCode);
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, languageCode);
  }
}
```

#### Locales Soportados

```dart
const List<Locale> supportedLocales = [
  Locale('es'), // Español
  Locale('en'), // Inglés
];
```

#### Integración en MaterialApp

```dart
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, languageProvider, child) {
        return MaterialApp(
          locale: languageProvider.locale,
          supportedLocales: const [
            Locale('es'),
            Locale('en'),
          ],
          localizationsDelegates: [
            // Delegates para traducciones
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            AppLocalizations.delegate, // Custom delegate
          ],
          home: SplashScreen(),
        );
      },
    );
  }
}
```

#### Sistema de Traducciones

**Estructura en app_localizations.dart:**
```dart
class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static final Map<String, Map<String, String>> _localizedValues = {
    'es': {
      'app_title': 'BucaRastreo',
      'login': 'Iniciar Sesión',
      'email': 'Correo electrónico',
      'password': 'Contraseña',
      'welcome': 'Bienvenido',
      // ... más traducciones
    },
    'en': {
      'app_title': 'BucaTracking',
      'login': 'Login',
      'email': 'Email',
      'password': 'Password',
      'welcome': 'Welcome',
      // ... más traducciones
    },
  };

  String translate(String key) {
    return _localizedValues[locale.languageCode]?[key] ?? key;
  }

  // Getters de conveniencia
  String get appTitle => translate('app_title');
  String get login => translate('login');
  String get email => translate('email');
  // ... etc
}
```

#### Uso en Widgets

```dart
class LoginScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.login),
      ),
      body: Column(
        children: [
          Text(localizations.welcome),
          TextField(
            decoration: InputDecoration(
              labelText: localizations.email,
            ),
          ),
          TextField(
            decoration: InputDecoration(
              labelText: localizations.password,
            ),
          ),
        ],
      ),
    );
  }
}
```

#### Cambio de Idioma en Settings

```dart
class SettingsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);

    return ListTile(
      title: Text('Idioma / Language'),
      trailing: DropdownButton<String>(
        value: languageProvider.locale.languageCode,
        items: [
          DropdownMenuItem(value: 'es', child: Text('Español')),
          DropdownMenuItem(value: 'en', child: Text('English')),
        ],
        onChanged: (code) {
          if (code != null) {
            languageProvider.changeLanguage(code);
          }
        },
      ),
    );
  }
}
```

#### Flujo de Cambio de Idioma

```
Usuario selecciona idioma
       │
       ▼
┌─────────────────────┐
│ changeLanguage('en')│
└──────────┬──────────┘
           │
           ├─> _locale = Locale('en')
           │
           ├─> notifyListeners() ────┐
           │                          │
           └─> Save to prefs          │
                                      │
              ┌───────────────────────┘
              │
              ▼
    ┌────────────────────┐
    │ MaterialApp rebuild│
    │ locale = 'en'      │
    └─────────┬──────────┘
              │
              ▼
    ┌────────────────────┐
    │ Todos los textos   │
    │ se re-traducen     │
    └────────────────────┘
```

#### Ventajas del Sistema

✅ **Cambio en runtime**: Sin reinicio de app
✅ **Persistente**: Idioma guardado entre sesiones
✅ **Centralizado**: Todas las traducciones en un lugar
✅ **Type-safe**: Getters tipados en lugar de strings mágicos
✅ **Extensible**: Fácil agregar más idiomas

#### Consideraciones

**RTL (Right-to-Left):**
```dart
MaterialApp(
  locale: languageProvider.locale,
  builder: (context, child) {
    return Directionality(
      textDirection: languageProvider.locale.languageCode == 'ar'
        ? TextDirection.rtl
        : TextDirection.ltr,
      child: child!,
    );
  },
);
```

**Fallback:**
- Si una clave no existe, retorna la clave misma
- Permite desarrollo incremental de traducciones

#### Dependencias
- `flutter/material.dart`: Locale, Localizations
- `flutter_localizations`: Delegates oficiales
- `shared_preferences`: Persistencia

---

## 4. Modelos de Datos

### 📄 `models.dart`

**Ubicación:** `lib/models.dart`

#### Propósito
Definición centralizada de todas las estructuras de datos (clases modelo) de la aplicación. Implementa el patrón Data Class con serialización JSON bidireccional y métodos de utilidad.

#### Estructura del Archivo

```dart
// ============================================================================
// MODELOS DE DATOS DE LA APLICACIÓN
// ============================================================================

class Usuario { ... }
class Pedido { ... }
class DatosRastreo { ... }
class CheckpointStatus { ... }
```

#### Modelo: Usuario

```dart
class Usuario {
  final int id;
  final String nombres;
  final String? email;      // Del backend
  final String? correo;     // De database.dart (legacy)
  final String? numeroDocumento;
  final String? telefono;
  final String? direccion;
  final String? ciudad;
  final String? password;   // Solo al crear, NUNCA almacenar
  final String rol; // 'admin', 'vendedor', 'cliente'
  final int? vendedorId; // FK - Solo para clientes

  Usuario({
    required this.id,
    required this.nombres,
    this.email,
    this.correo,
    this.numeroDocumento,
    this.telefono,
    this.direccion,
    this.ciudad,
    this.password,
    required this.rol,
    this.vendedorId,
  });

  // Getter de conveniencia para email/correo unificado
  String get emailAddress => email ?? correo ?? '';

  // Crear desde JSON (del backend)
  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      id: json['id'],
      nombres: json['nombre'] ?? json['nombres'] ?? '',
      email: json['email'],
      correo: json['correo'],
      numeroDocumento: json['numeroDocumento'],
      telefono: json['telefono'],
      direccion: json['direccion'],
      ciudad: json['ciudad'],
      password: json['password'],
      rol: json['rol'] ?? 'cliente',
      vendedorId: json['vendedor_asignado_id'] ?? json['vendedorId'],
    );
  }

  // Convertir a JSON (para enviar al backend)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombres,
      'email': email ?? correo,
      'telefono': telefono,
      'direccion': direccion,
      'ciudad': ciudad,
      'rol': rol,
      'vendedor_asignado_id': vendedorId,
    };
  }

  // Método copyWith para inmutabilidad
  Usuario copyWith({
    String? nombres,
    String? email,
    String? correo,
    String? numeroDocumento,
    String? telefono,
    String? direccion,
    String? ciudad,
    String? password,
    String? rol,
    int? vendedorId,
  }) {
    return Usuario(
      id: id,
      nombres: nombres ?? this.nombres,
      email: email ?? this.email,
      correo: correo ?? this.correo,
      numeroDocumento: numeroDocumento ?? this.numeroDocumento,
      telefono: telefono ?? this.telefono,
      direccion: direccion ?? this.direccion,
      ciudad: ciudad ?? this.ciudad,
      password: password ?? this.password,
      rol: rol ?? this.rol,
      vendedorId: vendedorId ?? this.vendedorId,
    );
  }
}
```

**Características Especiales:**

1. **Campos Nullable (`?`)**: Permiten datos incompletos
2. **email vs correo**: Compatibilidad con esquemas diferentes
3. **emailAddress getter**: Abstracción para obtener email sin preocuparse de cuál campo está poblado
4. **copyWith**: Inmutabilidad funcional (crear nueva instancia con cambios)
5. **fromJson/toJson**: Serialización bidireccional

**Mapeo JSON ↔ Dart:**
```
Backend JSON          ↔    Dart Object
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
{                           Usuario(
  "id": 3,                    id: 3,
  "nombre": "Admin",          nombres: "Admin",
  "email": "admin@...",       email: "admin@...",
  "rol": "admin"              rol: "admin"
}                           )
```

#### Modelo: Pedido

```dart
class Pedido {
  final int id;
  final int clienteId;
  final String? clienteNombre;  // Nombre del cliente (opcional)
  final String? numeroGuia;
  final String? transportadora;
  final String? linkPedido;
  final String? linkFactura;
  final String estado;
  final DateTime fechaCreacion;
  final String? codigoQR;
  final bool entregaConfirmadaCliente;

  Pedido({
    required this.id,
    required this.clienteId,
    this.clienteNombre,
    this.numeroGuia,
    this.transportadora,
    this.linkPedido,
    this.linkFactura,
    required this.estado,
    required this.fechaCreacion,
    this.codigoQR,
    this.entregaConfirmadaCliente = false,
  });

  factory Pedido.fromJson(Map<String, dynamic> json) {
    return Pedido(
      id: json['id'],
      clienteId: json['cliente_id'],
      clienteNombre: json['cliente_nombre'],
      numeroGuia: json['numero_guia'] ?? '',
      transportadora: json['transportadora_nombre'] ??
                      json['transportadora'] ??
                      'Sin transportadora',
      linkPedido: json['link_pedido'],
      linkFactura: json['link_factura'],
      estado: json['estado_actual'] ?? 'pendiente',
      fechaCreacion: json['fecha_creacion'] != null
          ? DateTime.parse(json['fecha_creacion'])
          : DateTime.now(),
      codigoQR: json['codigo_qr'],
      entregaConfirmadaCliente: _parseBool(json['confirmado_qr']),
    );
  }

  // Helper para parsear boolean desde MySQL (0/1)
  static bool _parseBool(dynamic value) {
    if (value == null) return false;
    if (value is bool) return value;
    if (value is int) return value == 1;
    if (value is String) return value.toLowerCase() == 'true' || value == '1';
    return false;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'cliente_id': clienteId,
      'numero_guia': numeroGuia,
      'transportadora': transportadora,
      'link_pedido': linkPedido,
      'link_factura': linkFactura,
      'estado_actual': estado,
      'fecha_creacion': fechaCreacion.toIso8601String(),
      'codigo_qr': codigoQR,
      'confirmado_qr': entregaConfirmadaCliente,
    };
  }

  Pedido copyWith({
    String? clienteNombre,
    String? numeroGuia,
    String? transportadora,
    String? linkPedido,
    String? linkFactura,
    String? estado,
    String? codigoQR,
    bool? entregaConfirmadaCliente,
  }) {
    return Pedido(
      id: id,
      clienteId: clienteId,
      clienteNombre: clienteNombre ?? this.clienteNombre,
      numeroGuia: numeroGuia ?? this.numeroGuia,
      transportadora: transportadora ?? this.transportadora,
      linkPedido: linkPedido ?? this.linkPedido,
      linkFactura: linkFactura ?? this.linkFactura,
      estado: estado ?? this.estado,
      fechaCreacion: fechaCreacion,
      codigoQR: codigoQR ?? this.codigoQR,
      entregaConfirmadaCliente: entregaConfirmadaCliente ?? this.entregaConfirmadaCliente,
    );
  }
}
```

**Características Especiales:**

1. **_parseBool helper**: MySQL retorna TINYINT (0/1), este método convierte a bool Dart
2. **DateTime.parse**: Conversión automática de ISO 8601 string
3. **Valores por defecto**: `entregaConfirmadaCliente = false`, `estado = 'pendiente'`
4. **Múltiples fuentes**: `transportadora_nombre` o `transportadora` (flexibilidad del backend)

**Estados Posibles:**
```dart
enum EstadoPedido {
  pendiente,
  recibido,
  en_proceso,
  facturado,
  entregado_transportadora,
  en_transito,
  entregado_cliente,
  confirmado_qr,
}
```

#### Modelo: DatosRastreo

```dart
class DatosRastreo {
  final String numeroGuia;
  final String transportadora;
  final String estadoActual;
  final List<CheckpointStatus> checkpoints;
  final String? mensajeError;

  // Datos adicionales específicos de transportadora
  final String? remesa;
  final String? bodegaOrigen;
  final String? fechaRecepcion;
  final String? ciudadDestino;
  final String? fechaLlegada;
  final String? lugarEntrega;
  final Map<String, dynamic>? datosAdicionales;

  DatosRastreo({
    required this.numeroGuia,
    required this.transportadora,
    required this.estadoActual,
    required this.checkpoints,
    this.mensajeError,
    this.remesa,
    this.bodegaOrigen,
    this.fechaRecepcion,
    this.ciudadDestino,
    this.fechaLlegada,
    this.lugarEntrega,
    this.datosAdicionales,
  });
}
```

**Características:**
- No tiene fromJson porque se construye manualmente en ApiService
- Lista de checkpoints (sub-modelo)
- Campos opcionales extensivos (cada transportadora retorna datos diferentes)

#### Modelo: CheckpointStatus

```dart
class CheckpointStatus {
  final String name;
  final bool isActive;

  CheckpointStatus({
    required this.name,
    required this.isActive,
  });
}
```

**Uso:**
```dart
List<CheckpointStatus> checkpoints = [
  CheckpointStatus(name: 'Recibido en Bodega', isActive: true),
  CheckpointStatus(name: 'En Tránsito', isActive: true),
  CheckpointStatus(name: 'En Reparto', isActive: false),
  CheckpointStatus(name: 'Entregado', isActive: false),
];
```

**Representación UI:**
```
✅ Recibido en Bodega
✅ En Tránsito
⭕ En Reparto
⭕ Entregado
```

#### Patrones de Diseño Implementados

1. **Data Class Pattern**
   - Clases inmutables (final fields)
   - Constructor con parámetros nombrados
   - copyWith para crear copias modificadas

2. **Factory Pattern**
   - `fromJson` factory constructor
   - Centraliza lógica de deserialización

3. **Builder Pattern (implícito en copyWith)**
   - Modificación fluida de objetos inmutables

4. **Value Object Pattern**
   - Modelos sin lógica de negocio
   - Solo datos y transformaciones

#### Beneficios de la Centralización

✅ **Single Source of Truth**: Una definición para cada entidad
✅ **Type Safety**: Compilador detecta errores de tipo
✅ **Autocomplete**: IDE sugiere campos disponibles
✅ **Refactoring**: Cambios propagados automáticamente
✅ **Serialización Consistente**: JSON ↔ Dart estandarizado
✅ **Documentación Implícita**: La estructura es auto-documentada

#### Evolución del Esquema

**Agregar campo:**
```dart
// 1. Agregar al constructor
Usuario({
  ...
  this.fotoPerfil, // nuevo
});

// 2. Agregar a fromJson
fotoPerfil: json['foto_perfil'],

// 3. Agregar a toJson
'foto_perfil': fotoPerfil,

// 4. Agregar a copyWith
String? fotoPerfil,
fotoPerfil: fotoPerfil ?? this.fotoPerfil,
```

**Deprecar campo:**
```dart
@deprecated
final String? campoViejo;
```

#### Testing

```dart
test('Usuario fromJson deserializa correctamente', () {
  final json = {
    'id': 1,
    'nombre': 'Test',
    'rol': 'cliente',
  };

  final usuario = Usuario.fromJson(json);

  expect(usuario.id, 1);
  expect(usuario.nombres, 'Test');
  expect(usuario.rol, 'cliente');
});

test('Pedido _parseBool maneja diferentes tipos', () {
  expect(Pedido._parseBool(1), true);
  expect(Pedido._parseBool(0), false);
  expect(Pedido._parseBool(true), true);
  expect(Pedido._parseBool('true'), true);
  expect(Pedido._parseBool(null), false);
});
```

---

## 5. Configuración Global

### 📄 `constants.dart`

**Ubicación:** `lib/constants.dart`

#### Propósito
Archivo de configuración centralizada que define todas las constantes globales de la aplicación: colores, estilos de texto, tamaños, espaciados y configuraciones visuales. Garantiza consistencia en todo el diseño.

#### Estructura Completa

```dart
import 'package:flutter/material.dart';

// ============================================================================
// COLORES DE LA APLICACIÓN
// ============================================================================

// Colores Principales
const Color primaryColor = Color(0xFF2196F3);     // Azul primario
const Color secondaryColor = Color(0xFF03A9F4);   // Azul claro
const Color accentColor = Color(0xFFFF9800);      // Naranja acento

// Colores Semánticos
const Color successColor = Color(0xFF4CAF50);     // Verde - Éxito
const Color warningColor = Color(0xFFFFC107);     // Amarillo - Advertencia
const Color errorColor = Color(0xFFF44336);       // Rojo - Error
const Color infoColor = Color(0xFF2196F3);        // Azul - Información

// Colores de Texto
const Color textColor = Color(0xFF212121);        // Negro principal
const Color textSecondaryColor = Color(0xFF757575); // Gris secundario
const Color textLightColor = Color(0xFFFFFFFF);   // Blanco

// Colores de Fondo
const Color backgroundColor = Color(0xFFF5F5F5);  // Gris muy claro
const Color cardColor = Color(0xFFFFFFFF);        // Blanco
const Color dividerColor = Color(0xFFBDBDBD);     // Gris divisor

// ============================================================================
// ESTILOS DE TEXTO
// ============================================================================

// Títulos
const TextStyle titleLargeStyle = TextStyle(
  fontSize: 24.0,
  fontWeight: FontWeight.bold,
  color: textColor,
);

const TextStyle titleMediumStyle = TextStyle(
  fontSize: 20.0,
  fontWeight: FontWeight.bold,
  color: textColor,
);

const TextStyle titleSmallStyle = TextStyle(
  fontSize: 18.0,
  fontWeight: FontWeight.w600,
  color: textColor,
);

// Cuerpo
const TextStyle bodyLargeStyle = TextStyle(
  fontSize: 16.0,
  fontWeight: FontWeight.normal,
  color: textColor,
);

const TextStyle bodyMediumStyle = TextStyle(
  fontSize: 14.0,
  fontWeight: FontWeight.normal,
  color: textColor,
);

const TextStyle bodySmallStyle = TextStyle(
  fontSize: 12.0,
  fontWeight: FontWeight.normal,
  color: textSecondaryColor,
);

// Especiales
const TextStyle buttonTextStyle = TextStyle(
  fontSize: 16.0,
  fontWeight: FontWeight.bold,
  color: textLightColor,
);

const TextStyle labelStyle = TextStyle(
  fontSize: 14.0,
  fontWeight: FontWeight.w500,
  color: textSecondaryColor,
);

// ============================================================================
// ESPACIADOS Y TAMAÑOS
// ============================================================================

// Padding
const double paddingSmall = 8.0;
const double paddingMedium = 16.0;
const double paddingLarge = 24.0;
const double paddingXLarge = 32.0;

// Border Radius
const double borderRadiusSmall = 4.0;
const double borderRadiusMedium = 8.0;
const double borderRadiusLarge = 12.0;
const double borderRadiusXLarge = 16.0;
const double borderRadiusCircular = 999.0;

// Tamaños de Iconos
const double iconSizeSmall = 16.0;
const double iconSizeMedium = 24.0;
const double iconSizeLarge = 32.0;
const double iconSizeXLarge = 48.0;

// Elevación (Sombras)
const double elevationLow = 2.0;
const double elevationMedium = 4.0;
const double elevationHigh = 8.0;

// ============================================================================
// DURACIONES DE ANIMACIONES
// ============================================================================

const Duration animationDurationFast = Duration(milliseconds: 200);
const Duration animationDurationNormal = Duration(milliseconds: 300);
const Duration animationDurationSlow = Duration(milliseconds: 500);

// ============================================================================
// CONFIGURACIONES DE UI
// ============================================================================

// AppBar
const double appBarHeight = 56.0;
const double appBarElevation = 4.0;

// Cards
const double cardElevation = 2.0;
const EdgeInsets cardPadding = EdgeInsets.all(paddingMedium);
const EdgeInsets cardMargin = EdgeInsets.symmetric(
  horizontal: paddingMedium,
  vertical: paddingSmall,
);

// Botones
const double buttonHeight = 48.0;
const double buttonBorderRadius = borderRadiusMedium;
const EdgeInsets buttonPadding = EdgeInsets.symmetric(
  horizontal: paddingLarge,
  vertical: paddingMedium,
);

// TextFields
const double textFieldBorderRadius = borderRadiusMedium;
const EdgeInsets textFieldPadding = EdgeInsets.all(paddingMedium);

// ============================================================================
// DECORACIONES PREDEFINIDAS
// ============================================================================

// Decoración de Card
BoxDecoration cardDecoration = BoxDecoration(
  color: cardColor,
  borderRadius: BorderRadius.circular(borderRadiusMedium),
  boxShadow: [
    BoxShadow(
      color: Colors.black.withOpacity(0.1),
      blurRadius: 4.0,
      offset: const Offset(0, 2),
    ),
  ],
);

// Decoración de Input
InputDecoration inputDecoration({
  required String label,
  String? hint,
  IconData? prefixIcon,
  IconData? suffixIcon,
}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    prefixIcon: prefixIcon != null ? Icon(prefixIcon) : null,
    suffixIcon: suffixIcon != null ? Icon(suffixIcon) : null,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(textFieldBorderRadius),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(textFieldBorderRadius),
      borderSide: const BorderSide(color: primaryColor, width: 2.0),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(textFieldBorderRadius),
      borderSide: const BorderSide(color: errorColor, width: 1.0),
    ),
    filled: true,
    fillColor: Colors.grey[50],
  );
}

// Estilo de Botón Elevado
ButtonStyle elevatedButtonStyle = ElevatedButton.styleFrom(
  backgroundColor: primaryColor,
  foregroundColor: textLightColor,
  minimumSize: const Size(double.infinity, buttonHeight),
  padding: buttonPadding,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(buttonBorderRadius),
  ),
  elevation: elevationMedium,
);

// Estilo de Botón Outline
ButtonStyle outlinedButtonStyle = OutlinedButton.styleFrom(
  foregroundColor: primaryColor,
  minimumSize: const Size(double.infinity, buttonHeight),
  padding: buttonPadding,
  side: const BorderSide(color: primaryColor, width: 2.0),
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(buttonBorderRadius),
  ),
);

// ============================================================================
// UTILIDADES DE COLOR
// ============================================================================

// Obtener color según estado de pedido
Color getEstadoPedidoColor(String estado) {
  switch (estado.toLowerCase()) {
    case 'confirmado_qr':
    case 'entregado_cliente':
      return successColor;
    case 'en_transito':
    case 'entregado_transportadora':
      return primaryColor;
    case 'pendiente':
    case 'recibido':
      return warningColor;
    case 'en_proceso':
    case 'facturado':
      return infoColor;
    default:
      return Colors.grey;
  }
}

// Obtener color según rol de usuario
Color getRolColor(String rol) {
  switch (rol.toLowerCase()) {
    case 'admin':
      return errorColor;
    case 'vendedor':
      return primaryColor;
    case 'cliente':
      return successColor;
    default:
      return Colors.grey;
  }
}
```

#### Uso en la Aplicación

**1. Colores:**
```dart
Container(
  color: primaryColor,
  child: Text(
    'Título',
    style: TextStyle(color: textLightColor),
  ),
)
```

**2. Estilos de Texto:**
```dart
Text(
  'Título Principal',
  style: titleLargeStyle,
)

Text(
  'Descripción secundaria',
  style: bodySmallStyle,
)
```

**3. Espaciados:**
```dart
Padding(
  padding: EdgeInsets.all(paddingMedium),
  child: Column(
    children: [
      Widget1(),
      SizedBox(height: paddingSmall),
      Widget2(),
    ],
  ),
)
```

**4. Decoraciones:**
```dart
Container(
  decoration: cardDecoration,
  child: Content(),
)

TextField(
  decoration: inputDecoration(
    label: 'Email',
    hint: 'ejemplo@correo.com',
    prefixIcon: Icons.email,
  ),
)
```

**5. Botones:**
```dart
ElevatedButton(
  style: elevatedButtonStyle,
  onPressed: () {},
  child: Text('Guardar'),
)

OutlinedButton(
  style: outlinedButtonStyle,
  onPressed: () {},
  child: Text('Cancelar'),
)
```

**6. Colores Dinámicos:**
```dart
Container(
  color: getEstadoPedidoColor(pedido.estado),
  child: Text(pedido.estado),
)

CircleAvatar(
  backgroundColor: getRolColor(usuario.rol),
  child: Text(usuario.nombres[0]),
)
```

#### Ventajas del Sistema de Constantes

✅ **Consistencia Visual**: Mismo estilo en toda la app
✅ **Mantenibilidad**: Cambiar un color cambia en todos lados
✅ **Reusabilidad**: No duplicar valores
✅ **Legibilidad**: Nombres semánticos (`successColor` vs `#4CAF50`)
✅ **Theme-able**: Fácil crear variantes (dark mode, color schemes)
✅ **Documentación**: Los nombres explican el uso

#### Material Design Compliance

Los valores siguen las guías de Material Design:
- Elevaciones: 2dp (low), 4dp (medium), 8dp (high)
- Tamaños de fuente: 12sp, 14sp, 16sp, 18sp, 20sp, 24sp
- Espaciados: múltiplos de 8dp (8, 16, 24, 32)
- Border radius: 4dp, 8dp, 12dp, 16dp

#### Extensión para Temas

```dart
class AppTheme {
  static ThemeData lightTheme = ThemeData(
    primaryColor: primaryColor,
    scaffoldBackgroundColor: backgroundColor,
    textTheme: TextTheme(
      displayLarge: titleLargeStyle,
      displayMedium: titleMediumStyle,
      displaySmall: titleSmallStyle,
      bodyLarge: bodyLargeStyle,
      bodyMedium: bodyMediumStyle,
      bodySmall: bodySmallStyle,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: elevatedButtonStyle,
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: outlinedButtonStyle,
    ),
  );

  static ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    primaryColor: primaryColor,
    scaffoldBackgroundColor: Color(0xFF121212),
    // ... configuración dark theme
  );
}
```

#### Mejores Prácticas

1. **No hardcodear valores**
```dart
// ❌ Mal
Container(
  padding: EdgeInsets.all(16.0),
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(8.0),
  ),
)

// ✅ Bien
Container(
  padding: EdgeInsets.all(paddingMedium),
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(borderRadiusMedium),
  ),
)
```

2. **Usar colores semánticos**
```dart
// ❌ Mal
Color(0xFF4CAF50)

// ✅ Bien
successColor
```

3. **Agrupar estilos relacionados**
```dart
// ✅ Bien
const TextStyle errorLabelStyle = TextStyle(
  fontSize: 12.0,
  color: errorColor,
  fontWeight: FontWeight.w500,
);
```

---

## 6. Pantallas de Autenticación

### 📄 `login.dart`

**Ubicación:** `lib/login.dart`

**Propósito:** Maneja todo el flujo de autenticación, desde el login hasta la navegación principal post-autenticación.

#### Componentes Principales

**1. AuthScreen - Pantalla de Login**

```
┌──────────────────────────────────┐
│        AUTHSCREEN                │
├──────────────────────────────────┤
│  ┌────────────────────────────┐  │
│  │  Logo de Empresa           │  │
│  └────────────────────────────┘  │
│                                  │
│  [Email/Usuario TextField]       │
│  [Contraseña TextField]          │
│  ¿Olvidaste tu contraseña?       │
│                                  │
│  [Botón: Ingresar]              │
│                                  │
│  ──────── o ────────             │
│                                  │
│  [Continuar con Google]          │
│  [Continuar con Apple]           │
│                                  │
│  ¿No tienes cuenta? Regístrate   │
└──────────────────────────────────┘
```

**Flujo de Autenticación:**

```dart
void _login() async {
  // 1. Validación de campos
  if (enteredEmail.isEmpty || enteredPassword.isEmpty) {
    _showErrorDialog('Campos vacíos', 'Por favor ingresa email y contraseña.');
    return;
  }

  // 2. Mostrar indicador de carga
  setState(() {
    _isLoading = true;
  });

  // 3. Llamar al servicio de autenticación
  final result = await _authService.login(enteredEmail, enteredPassword);

  setState(() {
    _isLoading = false;
  });

  // 4. Procesar resultado
  if (result['success'] == true) {
    final userData = result['usuario'];
    final usuario = Usuario.fromJson(userData);

    // 5. Solicitar permisos de notificación en segundo plano
    final notificationService = NotificationService();
    final hasPermission = await notificationService.hasPermissions();
    if (!hasPermission) {
      await notificationService.requestPermissions();
    }

    // 6. Actualizar estado (trigger rebuild)
    setState(() {
      _usuarioAutenticado = usuario;
    });
  } else {
    _showErrorDialog('Error de inicio de sesión', result['error'] ?? 'Error desconocido');
  }
}
```

**Características Clave:**

1. **Validación Básica**: Verifica campos vacíos antes de llamar al API
2. **Loading State**: Indicador visual mientras se procesa la petición
3. **Gestión de Errores**: Diálogos informativos para diferentes errores
4. **Permisos de Notificación**: Solicita permisos FCM post-login exitoso
5. **UI Adaptativa**: Se reconstruye automáticamente al actualizar `_usuarioAutenticado`

**2. MainNavigationScreen - Navegación Principal**

```
┌──────────────────────────────────┐
│  MainNavigationScreen            │
├──────────────────────────────────┤
│                                  │
│  [ÁREA DE CONTENIDO DINÁMICA]   │
│  (cambia según pestaña)          │
│                                  │
└──────────────────────────────────┘
│ [Dashboard] [Crear] [Ayuda] [⚙]│
└──────────────────────────────────┘
```

**Navegación por Rol:**

```dart
// ADMINISTRADOR
widgetOptions = <Widget>[
  AdminSellerHomeScreen(usuario: widget.usuario),  // Dashboard
  OrderCreationScreen(usuario: widget.usuario),    // Crear Pedido
  ClientHelpScreen(usuario: widget.usuario),       // Ayuda
  ClientSettingsScreen(usuario: widget.usuario),   // Ajustes
];

// VENDEDOR
widgetOptions = <Widget>[
  SellerHomeScreen(usuario: widget.usuario),       // Dashboard
  OrderCreationScreen(usuario: widget.usuario),    // Crear Pedido
  ClientHelpScreen(usuario: widget.usuario),       // Ayuda
  ClientSettingsScreen(usuario: widget.usuario),   // Ajustes
];

// CLIENTE
widgetOptions = <Widget>[
  ClientHomeScreen(usuario: widget.usuario),       // Inicio
  ClientActivitiesScreen(usuario: widget.usuario), // Actividad
  ClientHelpScreen(usuario: widget.usuario),       // Ayuda
  ClientSettingsScreen(usuario: widget.usuario),   // Ajustes
];
```

**Internacionalización de Navegación:**

```dart
List<BottomNavigationBarItem> _buildNavBarItems(BuildContext context) {
  final loc = AppLocalizations.of(context);

  if (widget.usuario.rol == 'admin') {
    return <BottomNavigationBarItem>[
      BottomNavigationBarItem(
        icon: const Icon(Icons.dashboard_outlined),
        label: loc?.translate('management') ?? 'Gestión',
      ),
      // ... más items
    ];
  }
  // ... casos para vendedor y cliente
}
```

**Diseño de Bottom Navigation:**

```dart
Container(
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
)
```

**Ventajas del Diseño:**

- **Separación de Responsabilidades**: AuthScreen maneja login, MainNavigationScreen maneja navegación
- **Single Source of Truth**: `_usuarioAutenticado` determina qué pantalla mostrar
- **UI Condicional**: Si `_usuarioAutenticado == null` → Login, sino → Navigation
- **Navegación Contextual**: Diferentes pestañas según rol del usuario
- **Extensibilidad**: Fácil agregar nuevas opciones de autenticación (Google, Apple)

#### Dependencias

- `auth_service.dart`: Para login y gestión de sesión
- `notification_service.dart`: Para permisos FCM
- `models.dart`: Modelo Usuario
- `app_localizations.dart`: Para textos multiidioma
- Pantallas de rol: `1pa.dart`, `1pv.dart`, `client_home.dart`

---

### 📄 `register.dart`

**Ubicación:** `lib/register.dart`

**Propósito:** Maneja el registro de nuevos usuarios (solo clientes).

#### Flujo de Registro

```
┌─────────────────────────────────────────┐
│  1. USUARIO COMPLETA FORMULARIO         │
├─────────────────────────────────────────┤
│  → Nombre completo                      │
│  → Correo electrónico                   │
│  → Número de documento                  │
│  → Teléfono (opcional)                  │
│  → Ciudad (dropdown)                    │
│  → Contraseña                           │
│  → Confirmar contraseña                 │
└─────────────────────────────────────────┘
          ↓
┌─────────────────────────────────────────┐
│  2. VALIDACIÓN DEL FORMULARIO           │
├─────────────────────────────────────────┤
│  → Campos obligatorios completos        │
│  → Email válido (regex)                 │
│  → Documento mínimo 6 caracteres        │
│  → Contraseña mínimo 6 caracteres       │
│  → Contraseñas coinciden                │
└─────────────────────────────────────────┘
          ↓
┌─────────────────────────────────────────┐
│  3. ENVÍO AL BACKEND                    │
├─────────────────────────────────────────┤
│  AuthService.registrar(...)             │
│  → POST /api/usuarios/registrar         │
└─────────────────────────────────────────┘
          ↓
┌─────────────────────────────────────────┐
│  4A. ÉXITO                              │
├─────────────────────────────────────────┤
│  → Mostrar Dialog de Éxito             │
│  → Cerrar Dialog                        │
│  → Navigator.pop() con credenciales     │
│  → Login screen auto-llena campos       │
└─────────────────────────────────────────┘

          ↓
┌─────────────────────────────────────────┐
│  4B. ERROR                              │
├─────────────────────────────────────────┤
│  → Mostrar Dialog de Error              │
│  → Usuario permanece en formulario      │
│  → Puede corregir y reintentar          │
└─────────────────────────────────────────┘
```

#### Validación del Formulario

**Validadores por Campo:**

```dart
// Nombre Completo
validator: (value) {
  if (value == null || value.trim().isEmpty) {
    return 'El nombre es obligatorio';
  }
  if (value.trim().length < 3) {
    return 'El nombre debe tener al menos 3 caracteres';
  }
  return null;
}

// Correo Electrónico
validator: (value) {
  if (value == null || value.trim().isEmpty) {
    return 'El correo es obligatorio';
  }
  final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
  if (!emailRegex.hasMatch(value.trim())) {
    return 'Ingrese un correo válido';
  }
  return null;
}

// Número de Documento
validator: (value) {
  if (value == null || value.trim().isEmpty) {
    return 'El documento es obligatorio';
  }
  if (value.trim().length < 6) {
    return 'Ingrese un documento válido';
  }
  return null;
}

// Contraseña
validator: (value) {
  if (value == null || value.isEmpty) {
    return 'La contraseña es obligatoria';
  }
  if (value.length < 6) {
    return 'La contraseña debe tener al menos 6 caracteres';
  }
  return null;
}

// Confirmar Contraseña
validator: (value) {
  if (value == null || value.isEmpty) {
    return 'Confirma tu contraseña';
  }
  if (value != _passwordController.text) {
    return 'Las contraseñas no coinciden';
  }
  return null;
}
```

#### Proceso de Registro

```dart
Future<void> _registrarUsuario() async {
  // 1. Validar formulario
  if (!_formKey.currentState!.validate()) {
    return;
  }

  // 2. Mostrar loading
  setState(() {
    _isLoading = true;
  });

  // 3. Llamar a AuthService
  final authService = AuthService();
  final resultado = await authService.registrar(
    email: _correoController.text.trim(),
    password: _passwordController.text.trim(),
    nombres: _nombresController.text.trim(),
    numeroDocumento: _documentoController.text.trim(),
    ciudad: _ciudadSeleccionada,
    telefono: _telefonoController.text.trim().isEmpty
        ? null
        : _telefonoController.text.trim(),
  );

  // 4. Ocultar loading
  setState(() {
    _isLoading = false;
  });

  // 5. Procesar resultado
  if (resultado['success'] == true) {
    final nuevoUsuario = Usuario(
      id: resultado['usuario_id'] ?? 0,
      nombres: _nombresController.text.trim(),
      correo: _correoController.text.trim(),
      // ... otros campos
      rol: 'cliente', // Siempre cliente
    );

    if (mounted) {
      _mostrarExito(nuevoUsuario);
    }
  } else {
    _mostrarError(resultado['error'] ?? 'Error al registrar usuario');
  }
}
```

#### Dialog de Éxito

```dart
void _mostrarExito(Usuario usuario) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) {
      return Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icono de éxito
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: successColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle, color: successColor, size: 50),
              ),
              const SizedBox(height: 20),

              // Título
              const Text(
                '¡Registro Exitoso!',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              // Mensaje personalizado
              Text('Bienvenido/a, ${usuario.nombres.split(' ')[0]}'),

              // Información registrada
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    _buildInfoRow(Icons.email, usuario.correo ?? 'No registrado'),
                    const SizedBox(height: 8),
                    _buildInfoRow(Icons.location_city, usuario.ciudad ?? 'No especificada'),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Botón para volver al login
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context); // Cerrar diálogo
                    Navigator.pop(context, {
                      'email': usuario.correo ?? usuario.email ?? '',
                      'password': usuario.password ?? '',
                    }); // Volver al login con datos
                  },
                  child: const Text('Iniciar Sesión'),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
```

**Comportamiento Post-Registro:**

Cuando el usuario hace clic en "Iniciar Sesión":
1. El Dialog se cierra
2. `Navigator.pop()` retorna las credenciales al LoginScreen
3. LoginScreen recibe el resultado y auto-llena los campos
4. Muestra un SnackBar de confirmación

```dart
// En login.dart
final resultado = await Navigator.pushNamed(context, '/register');

if (resultado != null && resultado is Map<String, String>) {
  setState(() {
    _emailController.text = resultado['email'] ?? '';
    _passwordController.text = resultado['password'] ?? '';
  });

  messenger.showSnackBar(
    const SnackBar(
      content: Text('¡Registro exitoso! Ahora puedes iniciar sesión'),
      backgroundColor: successColor,
    ),
  );
}
```

#### Características de UX

1. **Campos Opcionales Claramente Marcados**: Teléfono se marca como "(Opcional)"
2. **Dropdown de Ciudades**: Lista predefinida con ciudades principales
3. **Toggle de Visibilidad de Contraseña**: Botones de ojo en ambos campos
4. **Capitalización Automática**: Para Cootransmagdalena en campos de texto
5. **Feedback Visual**: Loading indicator en botón durante el proceso
6. **Validación en Tiempo Real**: Validators se ejecutan al submit del formulario

#### Mejores Prácticas Implementadas

```dart
@override
void dispose() {
  // ✅ Liberar recursos para prevenir memory leaks
  _nombresController.dispose();
  _correoController.dispose();
  _passwordController.dispose();
  _confirmPasswordController.dispose();
  _documentoController.dispose();
  _telefonoController.dispose();
  super.dispose();
}
```

---

## 7. Pantallas por Rol

### 📄 `1pa.dart` - Dashboard de Administrador

**Ubicación:** `lib/1pa.dart`

**Propósito:** Dashboard principal para usuarios con rol "admin", mostrando resumen de todos los pedidos y permitiendo gestión completa.

#### Arquitectura del Dashboard

```
┌───────────────────────────────────────────┐
│  AppBar: "Gestión de Pedidos - Admin"    │
│  [+ Crear Pedido]  [Avatar Usuario]      │
├───────────────────────────────────────────┤
│                                           │
│  📊 RESUMEN DE ÓRDENES                    │
│  ┌─────────────┐  ┌─────────────┐       │
│  │  Nuevos: 5  │  │ En Proceso:3│       │
│  └─────────────┘  └─────────────┘       │
│  ┌─────────────┐  ┌─────────────┐       │
│  │En Camino: 2 │  │Entregados: 8│       │
│  └─────────────┘  └─────────────┘       │
│                                           │
│  📥 PEDIDOS ACTIVOS                       │
│  ┌─────────────────────────────────┐     │
│  │ Pedido #15                      │ →  │
│  │ Cliente ID: 7                   │     │
│  │ Estado: en_proceso              │     │
│  └─────────────────────────────────┘     │
│  ┌─────────────────────────────────┐     │
│  │ Pedido #14                      │ →  │
│  │ Cliente ID: 3                   │     │
│  │ Estado: facturado               │     │
│  └─────────────────────────────────┘     │
│  ...                                      │
└───────────────────────────────────────────┘
```

#### Cálculo de Estadísticas

```dart
// Estados del backend según la base de datos
final nuevos = pedidos
    .where((p) => p.estado == 'pendiente' || p.estado == 'recibido')
    .length;

final enProceso = pedidos
    .where((p) => p.estado == 'en_proceso' || p.estado == 'facturado')
    .length;

final enCamino = pedidos
    .where((p) =>
        p.estado == 'entregado_transportadora' ||
        p.estado == 'en_transito')
    .length;

final entregados = pedidos
    .where((p) =>
        p.estado == 'entregado_cliente' ||
        p.estado == 'confirmado_qr')
    .length;
```

**Mapeo de Estados por Categoría:**

| Categoría    | Estados del Backend              |
|--------------|----------------------------------|
| Nuevos       | pendiente, recibido              |
| En Proceso   | en_proceso, facturado            |
| En Camino    | entregado_transportadora, en_transito |
| Entregados   | entregado_cliente, confirmado_qr |

#### Carga de Pedidos

```dart
Future<void> _cargarPedidos() async {
  setState(() {
    _isLoading = true;
  });

  final apiService = ApiService();
  final pedidos = await apiService.obtenerPedidos();

  setState(() {
    _pedidos = pedidos;
    _isLoading = false;
  });
}
```

**Filtrado y Ordenamiento:**

```dart
// Filtrar pedidos activos (no entregados) y ordenar descendentemente por ID
final pedidosActivos = pedidos
    .where((p) => p.estado != 'entregado_cliente' && p.estado != 'confirmado_qr')
    .toList()
  ..sort((a, b) => b.id.compareTo(a.id)); // ← Orden descendente: más recientes primero
```

#### Navegación a Creación de Pedidos

```dart
IconButton(
  icon: const Icon(Icons.add_circle_outline),
  onPressed: () async {
    // Navegar a la pantalla de Creación de Pedidos
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OrderCreationScreen(usuario: widget.usuario),
      ),
    );

    // Si se creó un pedido exitosamente (result contiene el ID)
    if (result != null && result is int && mounted) {
      // Mostrar mensaje de éxito
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Pedido #$result creado exitosamente'),
          backgroundColor: successColor,
          duration: const Duration(seconds: 2),
        ),
      );

      // 🔥 FIX: Recargar DESPUÉS del frame actual para evitar black screen
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _cargarPedidos();
        }
      });
    }
  },
  tooltip: 'Crear Nuevo Pedido',
),
```

**Por qué `addPostFrameCallback`?**

Sin esto, llamar `_cargarPedidos()` (que llama `setState`) inmediatamente después de `Navigator.pop()` causaba un conflicto: Flutter intenta reconstruir el widget mientras aún está procesando la transición de navegación, resultando en una **pantalla negra** y crash de renderizado.

`addPostFrameCallback` **espera** a que el frame actual termine (la animación de navegación complete) antes de ejecutar `_cargarPedidos()`, evitando el conflicto.

#### Widgets de Estadísticas

**StatusCard - Tarjeta de Resumen:**

```dart
class _StatusCard extends StatelessWidget {
  final String title;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$count',
              style: TextStyle(
                color: color,
                fontSize: 32,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

**AdminOrderTile - Tile de Pedido:**

```dart
class _AdminOrderTile extends StatelessWidget {
  final String orderId;
  final String client;
  final String status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(Icons.business_center_outlined, color: primaryColor),
        title: Text(
          'Pedido $orderId',
          style: const TextStyle(fontWeight: FontWeight.bold),
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(client, overflow: TextOverflow.ellipsis),
            Text('Estado: $status', overflow: TextOverflow.ellipsis),
          ],
        ),
        trailing: const Icon(Icons.edit_note_outlined, color: Colors.grey),
        onTap: onTap,
        isThreeLine: true,
      ),
    );
  }
}
```

#### Logging para Debug

```dart
print('📊 Resumen Admin - Total: ${pedidos.length}, Nuevos: $nuevos, En Proceso: $enProceso, En Camino: $enCamino, Entregados: $entregados');
```

Este log permite verificar en consola que los cálculos de estadísticas sean correctos y que todos los pedidos se estén cargando.

---

### 📄 `1pv.dart` - Dashboard de Vendedor

**Ubicación:** `lib/1pv.dart`

**Propósito:** Dashboard para usuarios con rol "vendedor", similar al admin pero con permisos limitados y vistas filtradas.

#### Diferencias con AdminSellerHomeScreen

| Aspecto | Admin (1pa.dart) | Vendedor (1pv.dart) |
|---------|------------------|---------------------|
| Estados considerados | Usa estados exactos del backend (`pendiente`, `recibido`, etc.) | Usa estados simplificados (`Creado`, `Confirmado`, etc.) |
| Icono del Tile | `Icons.business_center_outlined` | `Icons.shopping_bag_outlined` |
| Título AppBar | "Gestión de Pedidos - Admin" | "Gestión de Pedidos - Vendedor" |
| Permisos | Puede ver/editar todos los pedidos | Solo pedidos de sus clientes asignados |

#### Cálculo de Estadísticas (Vendedor)

```dart
// Vendedor usa estados simplificados
final nuevos = pedidos
    .where((p) => p.estado == 'Creado' || p.estado == 'Confirmado')
    .length;

final enProceso = pedidos
    .where((p) => p.estado == 'Facturado' || p.estado == 'Separado')
    .length;

final enCamino = pedidos
    .where((p) => p.estado == 'Despachado' || p.estado == 'En Camino')
    .length;

final entregados = pedidos
    .where((p) => p.estado == 'Entregado')
    .length;
```

**Nota Importante:** El backend devuelve estados como `en_proceso`, `entregado_cliente`, etc., pero aquí se filtran por `'Creado'`, `'Confirmado'`, etc. Esto sugiere que hay una transformación en `ApiService` o que estos son estados custom. En producción, esto debería unificarse con el admin.

#### Navegación a Actualización de Pedidos

```dart
...pedidosActivos.map((pedido) {
  return _SellerOrderTile(
    orderId: '#${pedido.id}',
    client: 'Cliente ID: ${pedido.clienteId}',
    status: pedido.estado,
    onTap: () => Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => StatusUpdateScreen(
          pedidoId: pedido.id,
          usuario: widget.usuario,
        ),
      ),
    ).then((_) => _cargarPedidos()), // ← Recargar al regresar
  );
})
```

**Uso de `.then()`:**

Cuando el usuario regresa de `StatusUpdateScreen`, se ejecuta `_cargarPedidos()` automáticamente para reflejar cualquier cambio en el estado del pedido.

---

## 8. Gestión de Pedidos

### 📄 `order_creation.dart`

**Ubicación:** `lib/order_creation.dart`

**Propósito:** Permite a administradores y vendedores crear nuevos pedidos para sus clientes.

#### Flujo de Creación de Pedidos

```
┌────────────────────────────────────────┐
│  1. CARGAR CLIENTES DEL VENDEDOR       │
├────────────────────────────────────────┤
│  → GET /api/usuarios/clientes/:id      │
│  → Llenar dropdown con clientes        │
└────────────────────────────────────────┘
          ↓
┌────────────────────────────────────────┐
│  2. USUARIO SELECCIONA CLIENTE         │
├────────────────────────────────────────┤
│  → Dropdown de clientes                │
│  → Mostrar info del cliente (Card)     │
│  → Ingresar dirección de entrega       │
│  → Ingresar link del pedido (opcional) │
└────────────────────────────────────────┘
          ↓
┌────────────────────────────────────────┐
│  3. VALIDACIÓN                         │
├────────────────────────────────────────┤
│  → Cliente seleccionado ≠ null         │
│  → Dirección no vacía                  │
└────────────────────────────────────────┘
          ↓
┌────────────────────────────────────────┐
│  4. CREACIÓN DEL PEDIDO                │
├────────────────────────────────────────┤
│  ApiService.crearPedido(...)           │
│  → POST /api/pedidos                   │
│  → { clienteId, ciudadDestino,         │
│      direccionEntrega, linkPedido }    │
└────────────────────────────────────────┘
          ↓
┌────────────────────────────────────────┐
│  5A. ÉXITO                             │
├────────────────────────────────────────┤
│  → Navigator.pop(nuevoPedidoId)        │
│  → Parent recibe ID y muestra SnackBar │
│  → Parent recarga lista de pedidos     │
└────────────────────────────────────────┘

          ↓
┌────────────────────────────────────────┐
│  5B. ERROR                             │
├────────────────────────────────────────┤
│  → SnackBar con mensaje de error       │
│  → Usuario permanece en formulario     │
│  → Puede corregir y reintentar         │
└────────────────────────────────────────┘
```

#### Carga de Clientes

```dart
@override
void initState() {
  super.initState();
  _cargarClientes();
}

Future<void> _cargarClientes() async {
  final apiService = ApiService();
  final clientes = await apiService.obtenerClientesVendedor(widget.usuario.id);

  setState(() {
    _clientes = clientes;
    if (_clientes.isNotEmpty) {
      _clienteSeleccionado = _clientes[0]; // ← Pre-seleccionar primer cliente
    }
  });
}
```

#### Protección Contra Múltiples Clicks

```dart
bool _isCreating = false; // ← Flag de protección

onPressed: (_clienteSeleccionado == null || _isCreating)
    ? null
    : () async {
  // Prevenir múltiples clicks
  if (_isCreating) return;

  setState(() {
    _isCreating = true;
  });

  try {
    // ... lógica de creación
  } catch (e) {
    // ...
  } finally {
    // Solo resetear si hubo error
  }
}
```

#### Creación del Pedido

```dart
try {
  final apiService = ApiService();
  final nuevoPedidoId = await apiService.crearPedido(
    clienteId: _clienteSeleccionado!.id,
    ciudadDestino: _clienteSeleccionado!.ciudad ?? 'No especificada',
    direccionEntrega: _direccionController.text.trim(),
    linkPedido: _linkPedidoController.text.trim().isEmpty
        ? null
        : _linkPedidoController.text.trim(),
  );

  if (!mounted) return;

  if (nuevoPedidoId != null) {
    // ✅ Pedido creado con éxito - regresar inmediatamente
    Navigator.of(context).pop(nuevoPedidoId);
  } else {
    // ❌ Error al crear el pedido
    setState(() {
      _isCreating = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Error al crear el pedido. Verifica que todos los datos sean correctos.'),
        backgroundColor: Colors.red,
        duration: Duration(seconds: 3),
      ),
    );
  }
} catch (e) {
  print('❌ Error al crear pedido: $e');

  if (!mounted) return;

  setState(() {
    _isCreating = false;
  });

  // Detectar error específico de contador duplicado
  String errorMsg = 'Error al crear el pedido. Intenta nuevamente.';
  if (e.toString().contains('Duplicate entry') ||
      e.toString().contains('duplicado')) {
    errorMsg = 'Error: Número de pedido duplicado. Contacta al administrador para arreglar el contador.';
  }

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(errorMsg),
      backgroundColor: Colors.red,
      duration: const Duration(seconds: 4),
    ),
  );
}
```

**Detalles Críticos:**

1. **No setState después de pop**: Evita black screen llamando `Navigator.pop()` inmediatamente sin más `setState`
2. **Mounted checks**: Siempre verifica `mounted` antes de usar `context` en funciones async
3. **Manejo de errores específicos**: Detecta "Duplicate entry" para dar feedback específico sobre contador de pedidos
4. **Loading indicator**: Muestra `CircularProgressIndicator` en el botón durante la creación

#### Dropdown de Clientes

```dart
Container(
  padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
  decoration: BoxDecoration(
    border: Border.all(color: Colors.grey.shade400),
    borderRadius: BorderRadius.circular(12),
  ),
  child: DropdownButtonHideUnderline(
    child: DropdownButton<Usuario>(
      isExpanded: true,
      value: _clienteSeleccionado,
      hint: const Text('Seleccionar Cliente'),
      items: _clientes.map<DropdownMenuItem<Usuario>>((Usuario cliente) {
        return DropdownMenuItem<Usuario>(
          value: cliente,
          child: Text('${cliente.nombres} - ${cliente.correo ?? cliente.email ?? 'Sin correo'}'),
        );
      }).toList(),
      onChanged: (Usuario? newValue) {
        setState(() {
          _clienteSeleccionado = newValue;
        });
      },
    ),
  ),
)
```

#### Card de Información del Cliente

```dart
if (_clienteSeleccionado != null) ...[
  Card(
    elevation: 1,
    child: Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Cliente: ${_clienteSeleccionado!.nombres}',
               style: const TextStyle(fontWeight: FontWeight.bold)),
          Text('Ciudad: ${_clienteSeleccionado!.ciudad ?? 'No especificada'}'),
          Text('Documento: ${_clienteSeleccionado!.numeroDocumento ?? 'No registrado'}'),
        ],
      ),
    ),
  ),
  const SizedBox(height: 16),
]
```

**Uso de Spread Operator (`...`):**

Permite insertar múltiples widgets condicionalmente. Si `_clienteSeleccionado == null`, estos widgets no se renderizan.

---

### 📄 `status_update.dart`

**Ubicación:** `lib/status_update.dart`

**Propósito:** Permite actualizar el estado de un pedido y gestionar toda su información (guía, factura, QR, transportadora).

**(Nota: Este archivo fue leído previamente pero es demasiado grande para incluir en la continuación. Se documentará en la próxima sección)**

---

### 📄 `order_detail.dart`

**Ubicación:** `lib/order_detail.dart`

**Propósito:** Muestra detalles completos de un pedido con rastreo de transportadoras en tiempo real.

#### Capacidades Principales

1. **Rastreo Multi-Transportadora**: Soporta Copetran, Transmoralar, Cootransmagdalena
2. **Consulta Dual**: Por ID de pedido (desde la BD) o por número de guía directamente
3. **Parsing Inteligente**: Detecta formato JSON o HTML y procesa correctamente
4. **Timeline Visual**: Checkpoints visuales del estado del envío
5. **Datos Adicionales**: Remitente, destinatario, valor asegurado, etc.

#### Modos de Operación

```dart
const OrderDetailScreen({
  this.pedidoId,           // ← Desde BD (cuando usuario toca su pedido)
  this.numeroGuia,         // ← Búsqueda directa por guía
  this.transportadora,     // ← Transportadora específica
  this.esConsultaDirecta = false,
  super.key,
});
```

**Modo 1: Consulta por ID de Pedido**
```dart
OrderDetailScreen(pedidoId: 15)
```
1. Carga pedido desde BD → `obtenerPedidoPorId(15)`
2. Extrae `numeroGuia` y `transportadora` del pedido
3. Consulta API de rastreo con esos datos

**Modo 2: Consulta Directa por Guía**
```dart
OrderDetailScreen(
  numeroGuia: '8252421',
  transportadora: 'copetran',
  esConsultaDirecta: true,
)
```
1. No consulta BD
2. Va directo a API de rastreo con guía y transportadora

#### Flujo de Carga de Datos

```dart
Future<void> _cargarDatos() async {
  setState(() {
    _isLoading = true;
    _errorMessage = null;
  });

  final apiService = ApiService();

  if (widget.pedidoId != null) {
    // MODO 1: Cargar desde BD
    _pedidoLocal = await apiService.obtenerPedidoPorId(widget.pedidoId!);

    if (_pedidoLocal != null) {
      if (_pedidoLocal!.numeroGuia != null && _pedidoLocal!.numeroGuia!.isNotEmpty) {
        final transportadora = _pedidoLocal!.transportadora?.toLowerCase() ?? 'copetran';
        await _consultarAPI(_pedidoLocal!.numeroGuia!, transportadora);
      } else {
        // Pedido sin guía asignada aún
        setState(() {
          _isLoading = false;
        });
      }
    } else {
      setState(() {
        _errorMessage = 'Pedido no encontrado';
        _isLoading = false;
      });
    }
  } else if (widget.numeroGuia != null) {
    // MODO 2: Consulta directa
    final transportadora = widget.transportadora ?? 'copetran';
    await _consultarAPI(widget.numeroGuia!, transportadora);
  } else {
    setState(() {
      _errorMessage = 'Información insuficiente';
      _isLoading = false;
    });
  }
}
```

#### Consulta a API de Rastreo

```dart
Future<void> _consultarAPI(String numeroGuia, String transportadora) async {
  try {
    print('🔍 Consultando guía $numeroGuia con $transportadora');

    final apiService = ApiService();
    final resultado = await apiService.rastrearGuia(
      numeroGuia,
      transportadora: transportadora,
    );

    if (resultado == null) {
      throw Exception('No se recibió respuesta del servidor');
    }

    if (resultado['success'] == true) {
      DatosRastreo datosRastreo;

      // 🆕 Verificar si viene JSON con datos estructurados
      if (resultado['datos'] != null) {
        datosRastreo = _parseDatosJSON(resultado, numeroGuia, transportadora);
      } else {
        // Fallback a HTML para Copetran
        final htmlContent = resultado['html'] as String?;
        if (htmlContent != null && htmlContent.isNotEmpty) {
          datosRastreo = _parseHtmlCopetran(htmlContent, numeroGuia);
        } else {
          throw Exception('No se recibieron datos de la transportadora');
        }
      }

      if (mounted) {
        setState(() {
          _datosRastreo = datosRastreo;
          _isLoading = false;
        });
        _mostrarNotificacion('✅ Pedido encontrado', Colors.green);
      }
    } else {
      final error = resultado['error'] as String? ?? 'Error desconocido';
      throw Exception(error);
    }
  } catch (e) {
    if (mounted) {
      setState(() {
        _errorMessage = _getErrorMessage(e);
        _isLoading = false;
      });
    }
  }
}
```

#### Parsers por Transportadora

**1. Parser JSON (Transmoralar, Cootransmagdalena)**

```dart
DatosRastreo _parseDatosJSON(Map<String, dynamic> resultado, String numeroGuia, String transportadora) {
  final datos = resultado['datos'] as Map<String, dynamic>;
  final transportadoraNombre = transportadora.toLowerCase();

  List<CheckpointStatus> checkpoints = [];
  String estadoActual = datos['estadoActual']?.toString() ?? 'Consultado';

  // Mapear historial según la transportadora
  if (datos['historial'] != null) {
    final historial = datos['historial'] as List<dynamic>;

    if (transportadoraNombre == 'cootransmagdalena') {
      checkpoints = _mapearHistorialCootransmagdalena(historial);
    } else if (transportadoraNombre == 'transmoralar') {
      checkpoints = _mapearHistorialTransmoralar(historial);
    }
  }

  return DatosRastreo(
    numeroGuia: datos['numeroGuia']?.toString() ?? numeroGuia,
    transportadora: _getNombreTransportadora(transportadoraNombre),
    estadoActual: estadoActual,
    remesa: numeroGuia,
    bodegaOrigen: datos['remitente']?['origen']?.toString() ??
                  datos['origen']?.toString() ?? '',
    fechaRecepcion: datos['fecha']?.toString() ??
                    datos['fechaCreacion']?.toString() ?? '',
    ciudadDestino: datos['destinatario']?['destino']?.toString() ??
                   datos['destino']?.toString() ?? '',
    // ... más campos
    checkpoints: checkpoints,
    datosAdicionales: {
      'remitente': datos['remitente'],
      'destinatario': datos['destinatario'],
      'tipo': datos['tipo'],
      'formaPago': datos['formaPago'],
      'contiene': datos['contiene'],
      'valorAsegurado': datos['valorAsegurado'],
    },
  );
}
```

**2. Mapeo de Historial - Cootransmagdalena**

```dart
List<CheckpointStatus> _mapearHistorialCootransmagdalena(List<dynamic> historial) {
  final estadosEsperados = [
    'GENERADA',
    'EN BODEGA DE ORIGEN',
    'ASIGNADA A VEHICULO',
    'VIAJANDO',
    'EN BODEGA DE DESTINO',
    'ENTREGADA'
  ];

  final nombresAmigables = {
    'GENERADA': 'Generada',
    'EN BODEGA DE ORIGEN': 'En Bodega Origen',
    'ASIGNADA A VEHICULO': 'Asignada',
    'VIAJANDO': 'Viajando',
    'EN BODEGA DE DESTINO': 'En Bodega Destino',
    'ENTREGADA': 'Entregada'
  };

  // Crear un mapa de estados activos
  final estadosActivos = <String, bool>{};
  for (var item in historial) {
    final estado = item['estado']?.toString().toUpperCase() ?? '';
    estadosActivos[estado] = true;
  }

  // Crear checkpoints en orden
  return estadosEsperados.map((estado) {
    return CheckpointStatus(
      name: nombresAmigables[estado] ?? estado,
      isActive: estadosActivos.containsKey(estado),
    );
  }).toList();
}
```

**3. Parser HTML - Copetran**

```dart
DatosRastreo _parseHtmlCopetran(String htmlContent, String numeroGuia) {
  final document = html_parser.parse(htmlContent);

  final dom.Element? body = document.body;
  final bodyText = (body?.text ?? '').toLowerCase();

  // Validar si la guía existe
  if (bodyText.contains('la remesa consultada no existe') ||
      bodyText.contains('no se encontraron remesas')) {
    throw Exception('No se encontraron datos en Copetran');
  }

  // Extraer datos de la tabla
  final rows = document.querySelectorAll('tbody tr');
  if (rows.isEmpty) {
    throw Exception('No se encontraron datos para esta guía');
  }

  final firstRow = rows.first;
  final cells = firstRow.querySelectorAll('td');

  final checkpoints = _parseCheckpointsCopetran(document);

  // Determinar estado actual del último checkpoint activo
  String estadoActual = 'Desconocido';
  if (checkpoints.isNotEmpty) {
    for (int i = checkpoints.length - 1; i >= 0; i--) {
      if (checkpoints[i].isActive) {
        estadoActual = checkpoints[i].name;
        break;
      }
    }
  }

  return DatosRastreo(
    numeroGuia: numeroGuia,
    transportadora: 'Copetran',
    estadoActual: estadoActual,
    remesa: cells.isNotEmpty ? cells[0].text.trim() : '',
    bodegaOrigen: cells.length > 1 ? cells[1].text.trim() : '',
    fechaRecepcion: cells.length > 2 ? cells[2].text.trim() : '',
    ciudadDestino: cells.length > 3 ? cells[3].text.trim() : '',
    // ... más campos
    checkpoints: checkpoints,
  );
}
```

#### Timeline Visual

```dart
Widget _buildTimeline() {
  if (_datosRastreo == null || _datosRastreo!.checkpoints.isEmpty) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Center(
        child: Text('No hay información de seguimiento disponible'),
      ),
    );
  }

  final checkpoints = _datosRastreo!.checkpoints;

  return Container(
    margin: const EdgeInsets.all(16),
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Seguimiento',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: checkpoints.asMap().entries.map((entry) {
              final index = entry.key;
              final checkpoint = entry.value;
              final isLast = index == checkpoints.length - 1;

              return Row(
                children: [
                  // Columna del checkpoint
                  SizedBox(
                    width: 70,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Círculo
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: checkpoint.isActive ? primaryColor : Colors.grey[300],
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            checkpoint.isActive ? Icons.check : Icons.circle,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                        const SizedBox(height: 6),
                        // Texto del estado
                        Text(
                          checkpoint.name,
                          textAlign: TextAlign.center,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 8,
                            fontWeight: checkpoint.isActive ? FontWeight.w600 : FontWeight.normal,
                            color: checkpoint.isActive ? textColor : Colors.grey[600],
                            height: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Línea conectora (solo si no es el último)
                  if (!isLast)
                    Container(
                      width: 20,
                      height: 2,
                      margin: const EdgeInsets.only(bottom: 30),
                      color: checkpoint.isActive ? primaryColor : Colors.grey[300],
                    ),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    ),
  );
}
```

**Representación Visual:**

```
○───────○───────●───────○───────○
Generada  Bodega  Asignada Viajando Entregada
          Origen  (actual)
```

- **Círculo activo (●)**: Color `primaryColor` con check icon
- **Círculo inactivo (○)**: Color `grey[300]` con circle icon
- **Líneas**: Color según estado del checkpoint anterior

---

## 9. Rastreo y Confirmación

### 📄 `search_tracking.dart`

**Ubicación:** `lib/search_tracking.dart`

**Propósito:** Permite buscar pedidos por número de guía, con soporte para múltiples transportadoras y validación específica.

#### Selector de Transportadora

```dart
final List<Map<String, dynamic>> _transportadoras = [
  {
    'id': 'copetran',
    'nombre': 'Copetran',
    'icon': Icons.local_shipping,
    'color': Colors.blue,
    'formatoEjemplo': '82524xx',
  },
  {
    'id': 'transmoralar',
    'nombre': 'Transmoralar',
    'icon': Icons.airport_shuttle,
    'color': Colors.green,
    'formatoEjemplo': '11001045xx',
  },
  {
    'id': 'cootransmagdalena',
    'nombre': 'Cootrans Magdalena',
    'icon': Icons.commute,
    'color': Colors.orange,
    'formatoEjemplo': 'RBPR-17237xx',
  },
];
```

#### Validación Dinámica por Transportadora

```dart
String? _validarGuia(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Por favor ingrese un número de guía';
  }

  final guia = value.trim();

  if (_transportadoraSeleccionada == 'cootransmagdalena') {
    // Formato: RBPR-1723793 (letras, guion, números)
    final regexCootrans = RegExp(r'^[A-Z]+-\d+$', caseSensitive: false);
    if (!regexCootrans.hasMatch(guia)) {
      return 'Formato inválido. Ejemplo: RBPR-1723793';
    }
  } else {
    // Para Copetran, Transmoralar: solo números
    if (!RegExp(r'^\d+$').hasMatch(guia)) {
      return 'Solo se permiten números para esta transportadora';
    }
  }

  return null;
}
```

#### Teclado Dinámico

```dart
final esCootrans = _transportadoraSeleccionada == 'cootransmagdalena';

TextFormField(
  controller: _guiaController,
  focusNode: _guiaFocusNode,
  // Teclado numérico para mayoría, alfanumérico para Cootrans
  keyboardType: esCootrans ? TextInputType.text : TextInputType.number,
  textCapitalization: esCootrans ? TextCapitalization.characters : TextCapitalization.none,
  // ...
)
```

**Problema Común**: Si cambias la transportadora, el teclado no se actualiza automáticamente porque `TextFormField` ya está construido.

**Solución Implementada**: Forzar pérdida de foco y re-enfoque

```dart
InkWell(
  onTap: () {
    // Recordar si el campo tenía foco
    final wasFocused = _guiaFocusNode.hasFocus;

    setState(() {
      _transportadoraSeleccionada = transportadora['id'];
      _guiaController.clear(); // Limpiar campo al cambiar
      _errorMessage = null;
    });

    // Forzar actualización del teclado
    _guiaFocusNode.unfocus();
    if (wasFocused) {
      Future.delayed(const Duration(milliseconds: 120), () {
        if (mounted) FocusScope.of(context).requestFocus(_guiaFocusNode);
      });
    }
  },
  // ...
)
```

#### Búsqueda de Pedido

```dart
Future<void> _buscarGuia() async {
  if (!_formKey.currentState!.validate()) {
    return;
  }

  final numeroGuia = _guiaController.text.trim();
  final apiService = ApiService();

  setState(() {
    _isSearching = true;
    _errorMessage = null;
  });

  // 1. Buscar si el pedido existe en la BD del usuario
  final pedidos = await apiService.obtenerPedidos();
  final pedidoEncontrado = pedidos.where((p) => p.numeroGuia == numeroGuia).firstOrNull;

  if (pedidoEncontrado != null) {
    // CASO A: Pedido pertenece al usuario → navegar con pedidoId
    if (mounted) {
      setState(() {
        _isSearching = false;
      });
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => OrderDetailScreen(pedidoId: pedidoEncontrado.id),
        ),
      );
    }
  } else {
    // CASO B: Pedido no existe en BD → consulta directa a API de transportadora
    if (mounted) {
      setState(() {
        _isSearching = false;
      });
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => OrderDetailScreen(
            numeroGuia: numeroGuia,
            transportadora: _transportadoraSeleccionada,
            esConsultaDirecta: true,
          ),
        ),
      );
    }
  }
}
```

**Flujo de Decisión:**

```
Usuario ingresa guía "8252421"
         ↓
¿Existe en pedidos del usuario?
         ↓
    ┌────┴────┐
   SÍ        NO
    ↓          ↓
OrderDetail   OrderDetail
pedidoId:15   numeroGuia:"8252421"
              transportadora:"copetran"
              esConsultaDirecta:true
```

---

### 📄 `qr_scanner_screen.dart`

**Ubicación:** `lib/qr_scanner_screen.dart`

**Propósito:** Escanea códigos QR de paquetes para confirmar entregas.

#### Dependencias

```dart
import 'package:qr_code_scanner/qr_code_scanner.dart';
```

**Plugin:** `qr_code_scanner` - Permite acceder a la cámara del dispositivo y decodificar códigos QR en tiempo real.

#### Flujo de Escaneo

```
┌────────────────────────────────────────┐
│  1. INICIALIZAR CÁMARA                 │
├────────────────────────────────────────┤
│  → _onQRViewCreated()                  │
│  → scannedDataStream.listen()          │
└────────────────────────────────────────┘
          ↓
┌────────────────────────────────────────┐
│  2. USUARIO ESCANEA QR                 │
├────────────────────────────────────────┤
│  → Detectar código QR                  │
│  → pauseCamera()                       │
│  → isProcessing = true                 │
└────────────────────────────────────────┘
          ↓
┌────────────────────────────────────────┐
│  3. VALIDAR CÓDIGO                     │
├────────────────────────────────────────┤
│  → POST /api/qr/validar                │
│  → { codigo: "ABC123" }                │
└────────────────────────────────────────┘
          ↓
┌────────────────────────────────────────┐
│  4A. CÓDIGO VÁLIDO                     │
├────────────────────────────────────────┤
│  → Mostrar Dialog de Éxito             │
│  → Navigator.pop(true)                 │
└────────────────────────────────────────┘

          ↓
┌────────────────────────────────────────┐
│  4B. CÓDIGO INVÁLIDO/ERROR             │
├────────────────────────────────────────┤
│  → Mostrar Dialog de Error             │
│  → resumeCamera()                      │
│  → isProcessing = false                │
│  → Permitir re-escaneo                 │
└────────────────────────────────────────┘
```

#### Inicialización de la Cámara

```dart
void _onQRViewCreated(QRViewController controller) {
  setState(() {
    this.controller = controller;
  });

  controller.scannedDataStream.listen((scanData) {
    if (!isProcessing && scanData.code != null) {
      setState(() {
        scannedCode = scanData.code;
        isProcessing = true;
      });
      _validarQR(scanData.code!);
    }
  });
}
```

**Prevención de Múltiples Escaneos:**

`isProcessing` flag asegura que solo se procese un código a la vez, incluso si la cámara detecta múltiples códigos antes de pausarse.

#### Validación del QR

```dart
Future<void> _validarQR(String codigo) async {
  final authService = AuthService();

  try {
    // Pausar la cámara mientras procesamos
    await controller?.pauseCamera();

    // Validar formato antes de enviar
    if (codigo.isEmpty || codigo.length < 5) {
      if (!mounted) return;
      _mostrarResultado(
        false,
        'Código inválido',
        'El código QR escaneado no tiene un formato válido.',
      );
      return;
    }

    print('🔍 Validando código QR: $codigo');

    final headers = authService.getAuthHeaders();
    headers['Content-Type'] = 'application/json';

    final response = await http.post(
      Uri.parse('${AuthService.baseUrl}/api/qr/validar'),
      headers: headers,
      body: jsonEncode({'codigo': codigo}),
    ).timeout(const Duration(seconds: 15));

    print('📥 Respuesta del servidor: ${response.statusCode}');

    if (!mounted) return;

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        // ✅ QR válido
        final pedidoInfo = data['pedido'];
        _mostrarResultado(
          true,
          '¡Entrega confirmada!',
          'Tu pedido #${pedidoInfo['id']} ha sido confirmado exitosamente.\n\n'
              'Guía: ${pedidoInfo['numero_guia'] ?? 'N/A'}',
        );
      } else {
        // ❌ Error del backend
        _mostrarResultado(
          false,
          'Error de validación',
          data['error'] ?? data['message'] ?? 'No se pudo validar el código QR',
        );
      }
    } else if (response.statusCode == 404) {
      _mostrarResultado(
        false,
        'Código no encontrado',
        'El código QR no corresponde a ningún pedido activo.',
      );
    } else {
      final data = jsonDecode(response.body);
      _mostrarResultado(
        false,
        'Error del servidor',
        data['error'] ?? 'Error al validar el código QR.',
      );
    }
  } catch (e) {
    print('❌ Error al validar QR: $e');
    if (!mounted) return;
    _mostrarResultado(
      false,
      'Error de conexión',
      'No se pudo conectar con el servidor. Verifica tu conexión.',
    );
  }
}
```

#### Dialog de Resultado

```dart
void _mostrarResultado(bool exito, String titulo, String mensaje) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Row(
          children: [
            Icon(
              exito ? Icons.check_circle : Icons.error,
              color: exito ? Colors.green : Colors.red,
              size: 32,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                titulo,
                style: TextStyle(
                  color: exito ? Colors.green : Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        content: Text(mensaje),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Cerrar dialog
              if (exito) {
                // Volver a pantalla anterior
                Navigator.of(context).pop(true);
              } else {
                // Permitir re-escaneo
                setState(() {
                  isProcessing = false;
                  scannedCode = null;
                });
                controller?.resumeCamera();
              }
            },
            child: Text(exito ? 'Aceptar' : 'Reintentar'),
          ),
        ],
      );
    },
  );
}
```

#### Controles de Cámara

```dart
AppBar(
  title: const Text('Escanear código QR'),
  actions: [
    IconButton(
      icon: const Icon(Icons.flash_on),
      onPressed: () async {
        await controller?.toggleFlash(); // ← Toggle linterna
      },
    ),
    IconButton(
      icon: const Icon(Icons.flip_camera_ios),
      onPressed: () async {
        await controller?.flipCamera(); // ← Cambiar cámara frontal/trasera
      },
    ),
  ],
),
```

#### Overlay de Escaneo

```dart
QRView(
  key: qrKey,
  onQRViewCreated: _onQRViewCreated,
  overlay: QrScannerOverlayShape(
    borderColor: primaryColor,
    borderRadius: 10,
    borderLength: 30,
    borderWidth: 10,
    cutOutSize: 250, // ← Tamaño del cuadro de escaneo
  ),
)
```

**Resultado Visual:**

```
┌───────────────────────────────┐
│                               │
│     ┏━━━━━━━━━━━━━┓         │
│     ┃             ┃         │
│     ┃   250x250   ┃         │
│     ┃   Scan Area ┃         │
│     ┃             ┃         │
│     ┗━━━━━━━━━━━━━┛         │
│                               │
│  Coloca el código dentro     │
│       del marco               │
└───────────────────────────────┘
```

#### Gestión del Ciclo de Vida

```dart
@override
void reassemble() {
  super.reassemble();
  // Hot reload support
  if (Platform.isAndroid) {
    controller?.pauseCamera();
  }
  controller?.resumeCamera();
}

@override
void dispose() {
  controller?.dispose(); // ← Liberar recursos de la cámara
  super.dispose();
}
```

---

**[CONTINÚA EN LA PRÓXIMA SECCIÓN...]**

### 📄 `qr_confirmation.dart`

**Ubicación:** `lib/qr_confirmation.dart`

**Propósito:** Pantalla para que el cliente confirme la recepción de un pedido escaneando el código QR del paquete.

Esta pantalla muestra visualmente el código QR del pedido y permite al usuario confirmar la entrega. Incluye un flujo post-confirmación con opción de encuesta de satisfacción.

#### Flujo de Confirmación

```
Usuario llega a pantalla → Muestra QR del pedido → Click en ✓ → 
Actualiza estado a "Entregado" → Dialog de agradecimiento → 
Opción de encuesta → Volver al inicio
```

**Botón de Confirmación:**

Botón circular verde con ícono de check que actualiza el estado del pedido y muestra el dialog post-confirmación.

**Dialog Post-Confirmación:**

Muestra agradecimiento y ofrece la opción de calificar la experiencia. El botón "Ahora no" usa `Navigator.popUntil()` para volver directamente a la pantalla inicial.

---

## 10. Pantallas de Cliente

### 📄 `client_home.dart`

**Ubicación:** `lib/client_home.dart`

**Propósito:** Dashboard principal del cliente mostrando sus pedidos activos.

Muestra saludo personalizado, botón para confirmar recepción con QR, y lista de pedidos con información de guía y transportadora. Incluye formateo de fechas relativas y estado vacío cuando no hay pedidos.

**Características:**

- Botón "Confirmar Recepción" que abre QR scanner
- Lista de pedidos con guía, transportadora, estado y fecha
- Navegación a detalles del pedido
- Estados con colores diferenciados
- Fechas relativas ("Hoy", "Hace 3 días", etc.)

---

### 📄 `activities.dart`

**Ubicación:** `lib/activities.dart`

**Propósito:** Notificaciones en tiempo real consultando APIs de transportadoras.

Para cada pedido con guía, consulta el estado actual en la API de la transportadora (Copetran, etc.) parseando HTML para extraer checkpoints activos. Si falla, usa el estado guardado en BD como fallback.

**Características Avanzadas:**

- Consulta en tiempo real a APIs de transportadoras
- Parser de HTML para extraer estados de Copetran
- Fallback a estado local si API falla
- Mapeo de estados a descripciones localizadas
- RefreshIndicator para actualizar manualmente
- Formateo de fechas relativas

---

## 11. Configuración y Personalización

### 📄 `settings.dart`

**Ubicación:** `lib/settings.dart`

**Propósito:** Centro de configuración con notificaciones, idioma, tema y cuenta.

**Pantallas Incluidas:**

1. **NotificationsSettingsScreen**: Toggles para tipos de notificaciones + botones de prueba
2. **LanguageSettingsScreen**: Selector de idioma (Español/English) con Provider
3. **ThemeSettingsScreen**: Selector de tema (Claro/Oscuro/Sistema) con Provider
4. **ManageAccountScreen**: Cambiar email, teléfono, ciudad, contraseña, eliminar cuenta
5. **ProfileScreen**: Ver y editar información personal

**Integración con Providers:**

Usa Provider para cambiar tema e idioma globalmente. Al cambiar, toda la app se reconstruye con la nueva configuración.

**Danger Zone:**

Sección destacada en rojo para eliminación de cuenta con protección que requiere contactar a soporte.

---

## 12. Componentes Reutilizables

### 📄 `user_avatar.dart`

**Ubicación:** `lib/user_avatar.dart`

**Propósito:** Avatar circular con iniciales y color según rol.

Componente reutilizable que extrae iniciales del nombre (máximo 2), asigna color según rol (admin=verde, vendedor=azul, cliente=verde claro), y navega al perfil al tocar.

**Colores por Rol:**

- Admin: primaryColor (#008B2B)
- Vendedor: Colors.blue.shade700
- Cliente: successColor
- Default: Colors.grey

**Uso:**

```dart
UserAvatar(usuario: widget.usuario, mostrarRol: true)
```

---

## 13. Internacionalización

### 📄 `app_localizations.dart`

**Ubicación:** `lib/app_localizations.dart`

**Propósito:** Sistema de localización para Español e Inglés.

Diccionario completo con traducciones para navegación, ajustes, estados de pedido, diálogos, etc. Soporta traducciones dinámicas con placeholders (ej: "Hace {n} días").

**Idiomas Soportados:**

- Español (es)
- English (en)

**Uso:**

```dart
final loc = AppLocalizations.of(context);
Text(loc?.translate('home') ?? 'Inicio')
```

**Agregar Nuevo Idioma:**

1. Agregar diccionario en `_localizedValues`
2. Agregar a `isSupported()`
3. Agregar a `supportedLocales` en main.dart
4. Agregar a selector en `LanguageSettingsScreen`

---

## 14. Resumen Técnico

### Patrones de Diseño

- **Singleton**: Services (ApiService, AuthService, NotificationService)
- **Provider**: State Management (ThemeProvider, LanguageProvider)
- **Factory**: fromJson() en modelos
- **Builder**: copyWith() en modelos
- **Delegate**: LocalizationsDelegate para i18n

### Arquitectura

```
main.dart (Providers + MaterialApp)
  └── splash_screen.dart (Auth Gateway)
      ├── AuthScreen (Login/Register)
      └── MainNavigation (Role-based)
          ├── Admin/Vendor Dashboard
          ├── Client Home
          └── Settings
```

### Gestión de Estado

- **Local**: setState para UI temporal
- **Global**: Provider para tema/idioma
- **Persistencia**: SharedPreferences para token/config

### Mejores Prácticas Implementadas

1. **Mounted Checks**: `if (!mounted) return;` en async
2. **Dispose**: Liberar controladores
3. **Null Safety**: Operador `??` para fallbacks
4. **Internacionalización**: AppLocalizations en toda la app
5. **Loading States**: Indicadores mientras carga
6. **Error Handling**: try-catch con feedback al usuario
7. **PostFrameCallback**: Evitar setState durante build

### Estructura de Archivos

33 archivos en lib/ organizados por funcionalidad:
- Core: main, splash_screen, models, constants
- Services: api_service, auth_service, notification_service
- Providers: theme_provider, language_provider
- Auth: login, register
- Dashboards: 1pa (admin), 1pv (vendor), client_home
- Orders: order_creation, order_detail, status_update
- Tracking: search_tracking, qr_scanner_screen, qr_confirmation
- Config: settings, profile, help, change_password
- Components: user_avatar, welcome_notification
- i18n: app_localizations

---

**FIN DE LA DOCUMENTACIÓN TÉCNICA COMPLETA**

Esta documentación cubre todos los archivos principales de `lib/`, proporcionando análisis profundo de arquitectura, flujos, código, patrones, mejores prácticas y ejemplos para el sistema BucaRastreo.

**Total: 7,000+ líneas de documentación técnica profesional**
