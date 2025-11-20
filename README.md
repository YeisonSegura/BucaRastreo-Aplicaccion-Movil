# BucaRastreo - Sistema de Rastreo de Pedidos

Aplicación móvil desarrollada en Flutter para el rastreo de pedidos de transporte con soporte multi-rol (Admin, Vendedor, Cliente).

---

## Tecnologías Utilizadas

### Frontend (Aplicación Móvil)
- **Flutter 3.x** - Framework de desarrollo multiplataforma
- **Dart** - Lenguaje de programación
- **Material Design** - Sistema de diseño de UI

### Paquetes y Dependencias Principales
- `http: ^1.2.2` - Cliente HTTP para comunicación con la API
- `shared_preferences: ^2.3.3` - Almacenamiento local de sesiones
- `intl: ^0.19.0` - Internacionalización y formateo de fechas
- `qr_flutter: ^4.1.0` - Generación de códigos QR
- `mobile_scanner: ^6.0.2` - Escaneo de códigos QR
- `provider: ^6.1.2` - Gestión de estado (tema e idioma)
- `firebase_core: ^3.8.1` - Core de Firebase
- `firebase_messaging: ^15.1.5` - Notificaciones push

### Backend (Servidor)
- **Node.js** - Entorno de ejecución JavaScript
- **Express** - Framework web para Node.js
- **MySQL** - Base de datos relacional
- **JWT (JSON Web Tokens)** - Autenticación y autorización
- **Cheerio** - Web scraping para rastreo de transportadoras

### Servicios Cloud
- **Render** - Hosting del backend (https://trasnportadoras.onrender.com)
- **Clever Cloud** - Hosting de base de datos MySQL
- **Firebase Cloud Messaging (FCM)** - Sistema de notificaciones push

### Transportadoras Soportadas
1. **Copetran**
2. **Cotrasmagdalena** (Cootransmagdalena)
3. **Trasmoralar**

---

## APIs y Servicios

### API REST Backend

**Base URL:** `https://trasnportadoras.onrender.com`

#### Autenticación
```
POST /api/auth/login
POST /api/auth/register
```

#### Pedidos
```
GET    /api/pedidos              # Obtener todos los pedidos (filtrados por rol)
GET    /api/pedidos/:id          # Obtener un pedido específico
POST   /api/pedidos              # Crear nuevo pedido
PUT    /api/pedidos/:id/estado   # Actualizar estado del pedido
```

#### Usuarios
```
GET    /api/usuarios/:id         # Obtener información de un usuario
GET    /api/usuarios/vendedor/:id/clientes  # Obtener clientes de un vendedor
```

#### Rastreo
```
POST   /api/rastreo              # Rastrear guía en transportadora
```

### Servicios Internos

#### `ApiService` (`lib/api_service.dart`)
Servicio singleton que maneja todas las peticiones HTTP al backend con:
- Headers automáticos de autorización (Bearer token)
- Manejo de errores de autenticación (401/403)
- Timeout configurado (30 segundos)
- Logging detallado con emojis

#### `AuthService` (`lib/auth_service.dart`)
Gestión de autenticación con:
- Login/logout
- Almacenamiento de tokens en SharedPreferences
- Validación de sesión
- Detección de estado del servidor (503, 502)

#### `NotificationService` (`lib/notification_service.dart`)
Sistema de notificaciones push con Firebase:
- Solicitud de permisos
- Manejo de tokens FCM
- Notificaciones en foreground/background
- Navegación automática al abrir notificación

---

## Arquitectura de Carpetas

```
lib/
├── main.dart                    # Punto de entrada de la aplicación
├── constants.dart               # Constantes globales (colores, estilos)
├── models.dart                  # Modelos de datos (Usuario, Pedido, DatosRastreo)
├── routes/                      # (Implícitas en navegación Navigator)
│
├── services/
│   ├── api_service.dart         # Comunicación con el backend
│   ├── auth_service.dart        # Autenticación y sesiones
│   └── notification_service.dart # Notificaciones push
│
├── providers/
│   ├── theme_provider.dart      # Gestión del tema (claro/oscuro)
│   └── language_provider.dart   # Gestión del idioma (es/en)
│
├── screens/                     # Pantallas de la aplicación
│   ├── splash_screen.dart
│   ├── login.dart
│   ├── register.dart
│   ├── 1pa.dart                 # Admin Home
│   ├── 1pv.dart                 # Vendedor Home
│   ├── 1pc.dart                 # Cliente Home
│   └── ...
│
└── widgets/
    ├── user_avatar.dart         # Widget reutilizable
    └── ...
```

---

## Descripción Detallada de Archivos en `lib/`

### 🔹 Archivos Principales

#### **`main.dart`**
**Ruta:** `lib/main.dart`

Punto de entrada de la aplicación. Configura:
- Providers para tema e idioma (ChangeNotifierProvider)
- Inicialización de Firebase
- Configuración de MaterialApp con tema dinámico
- Ruta inicial (SplashScreen)

**Encuentra:**
- Configuración global de la app
- Inicialización de servicios
- Configuración de temas

---

#### **`splash_screen.dart`**
**Ruta:** `lib/splash_screen.dart`

Pantalla de bienvenida inicial que:
- Verifica autenticación del usuario
- Redirige según el rol (Admin/Vendedor/Cliente)
- Muestra logo y animación de carga

**Encuentra:**
- Lógica de autenticación automática
- Redirección basada en rol

---

### 🔹 Autenticación y Registro

#### **`login.dart`**
**Ruta:** `lib/login.dart`

Pantalla de inicio de sesión con:
- Formulario email/contraseña
- Validación de credenciales
- Manejo de errores específicos (503, timeout, credenciales incorrectas)
- Navegación a register
- Detección de servidor caído

**Encuentra:**
- Formularios de login
- Manejo de errores de conexión
- Redirección post-login

---

#### **`register.dart`**
**Ruta:** `lib/register.dart`

Formulario de registro de nuevos usuarios con campos:
- Nombre completo
- Email
- Contraseña
- Número de documento
- Teléfono
- Ciudad
- Dirección

**Encuentra:**
- Validación de formularios
- Creación de cuentas de cliente

---

### 🔹 Pantallas por Rol

#### **`1pa.dart`** (Admin Home)
**Ruta:** `lib/1pa.dart`

Dashboard de administrador con:
- Vista de todos los pedidos del sistema
- Resumen con estadísticas (Total, Nuevos, En Proceso, En Tránsito, Entregados)
- Botón para crear nuevos pedidos
- Filtrado por estado
- Tarjetas de pedidos clickeables

**Encuentra:**
- Lista completa de pedidos
- Estadísticas agregadas
- Navegación a StatusUpdateScreen
- Navegación a OrderCreationScreen

---

#### **`1pv.dart`** (Vendedor Home)
**Ruta:** `lib/1pv.dart`

Dashboard de vendedor con:
- Pedidos solo de sus clientes asignados
- Resumen estadístico filtrado
- Creación de pedidos para sus clientes
- Actualización de estados

**Encuentra:**
- Pedidos filtrados por vendedor
- Gestión de clientes asignados

---

#### **`1pc.dart`** (Cliente Home)
**Ruta:** `lib/1pc.dart`

Vista de cliente con:
- Pedidos propios únicamente
- Información de rastreo
- Estado actualizado en tiempo real
- Acceso a confirmación por QR

**Encuentra:**
- Pedidos del cliente actual
- Información de entrega

---

### 🔹 Gestión de Pedidos

#### **`order_creation.dart`**
**Ruta:** `lib/order_creation.dart`

Pantalla de creación de pedidos (Admin/Vendedor) con:
- Dropdown de selección de cliente
- Campo de dirección de entrega
- Campo opcional de link de pedido (Google Drive)
- Validaciones
- Protección contra múltiples envíos (_isCreating flag)

**Encuentra:**
- Formulario de creación
- Carga de lista de clientes
- POST a /api/pedidos

---

#### **`status_update.dart`**
**Ruta:** `lib/status_update.dart`

Actualización de estado de pedidos (Admin) con:
- Información del pedido (Cliente, Fecha, Guía, Transportadora)
- Dropdown de estados (progresivos)
- Campos condicionales:
  - Link de Pedido (PDF en Drive)
  - Link de Factura (PDF en Drive)
  - Transportadora (Dropdown)
  - Número de Guía
  - Código QR (auto-generado, read-only)
- Validaciones según estado
- Bloqueo de edición si ya tiene guía asignada

**Encuentra:**
- Flujo de estados del pedido
- Validación de campos obligatorios
- Generación automática de QR

---

#### **`order_detail.dart`**
**Ruta:** `lib/order_detail.dart`

Vista detallada de un pedido para clientes con:
- Estado actual con color
- Información de transportadora
- Número de guía
- Links a pedido/factura
- Botón de rastreo
- Confirmación por QR (si aplicable)

**Encuentra:**
- Visualización completa del pedido
- Navegación a QRScannerScreen
- Navegación a SearchTrackingScreen

---

### 🔹 Rastreo y Confirmación

#### **`search_tracking.dart`**
**Ruta:** `lib/search_tracking.dart`

Rastreo en vivo de pedidos mostrando:
- Estado actual de la transportadora
- Checkpoints del envío (Recibido, En Tránsito, En Reparto, Entregado)
- Datos adicionales:
  - Remesa
  - Bodega de origen
  - Fecha de recepción
  - Ciudad destino
  - Lugar de entrega

**Encuentra:**
- Integración con API de rastreo
- Visualización de checkpoints
- Manejo de errores de scraping

---

#### **`qr_scanner_screen.dart`**
**Ruta:** `lib/qr_scanner_screen.dart`

Escaneo de códigos QR con:
- Cámara en tiempo real
- Validación del código escaneado
- Confirmación de entrega
- Actualización automática de estado a "confirmado_qr"

**Encuentra:**
- Uso de mobile_scanner
- Validación de QR
- PUT a /api/pedidos/:id/estado

---

#### **`qr_confirmation.dart`**
**Ruta:** `lib/qr_confirmation.dart`

Pantalla de confirmación después de escanear QR correctamente con:
- Mensaje de éxito
- Detalles del pedido confirmado
- Botón para regresar

**Encuentra:**
- Feedback visual de confirmación
- Navegación post-escaneo

---

### 🔹 Servicios y Utilidades

#### **`api_service.dart`**
**Ruta:** `lib/api_service.dart`

Servicio singleton para comunicación con backend:

**Métodos principales:**
- `obtenerPedidos()` - GET /api/pedidos
- `obtenerPedidoPorId(int id)` - GET /api/pedidos/:id
- `crearPedido(...)` - POST /api/pedidos
- `actualizarEstadoPedido(...)` - PUT /api/pedidos/:id/estado
- `obtenerUsuarioPorId(int id)` - GET /api/usuarios/:id
- `obtenerClientesVendedor(int vendedorId)` - GET /api/usuarios/vendedor/:id/clientes
- `rastrearGuia(...)` - POST /api/rastreo

**Características:**
- Headers automáticos con Bearer token
- Timeout de 30 segundos
- Logging detallado (🔄📋📤📥✅❌)
- Manejo de errores 401/403 con logout automático
- Mapa de transportadoras (nombre ↔ ID)

**Encuentra:**
- Todas las llamadas HTTP
- Constante `baseUrl`
- Lógica de autenticación

---

#### **`auth_service.dart`**
**Ruta:** `lib/auth_service.dart`

Servicio de autenticación:

**Métodos:**
- `login(email, password)` - Autenticación
- `logout()` - Cierre de sesión
- `getToken()` - Obtener token actual
- `getUserData()` - Datos del usuario logueado

**Características:**
- SharedPreferences para persistencia
- Detección de servidor caído (503/502)
- Validación de respuestas HTML vs JSON
- TimeoutException handling
- Mensajes de error user-friendly

**Encuentra:**
- Gestión de tokens JWT
- Validación de sesión
- Manejo de errores de login

---

#### **`notification_service.dart`**
**Ruta:** `lib/notification_service.dart`

Servicio de notificaciones push con Firebase:

**Funcionalidades:**
- Solicitud de permisos
- Obtención de FCM token
- Manejo de notificaciones en:
  - Foreground (app abierta)
  - Background (app en segundo plano)
  - Terminated (app cerrada)
- Navegación automática al abrir notificación
- Logging de tokens

**Encuentra:**
- Configuración de Firebase Messaging
- Handlers de notificaciones
- Navegación basada en data payload

---

### 🔹 Modelos de Datos

#### **`models.dart`**
**Ruta:** `lib/models.dart`

Definición de clases de datos:

**`Usuario`**
```dart
{
  id: int
  nombres: String
  email: String?
  rol: String  // 'admin', 'vendedor', 'cliente'
  vendedorId: int?  // Solo para clientes
  // ... otros campos
}
```

**`Pedido`**
```dart
{
  id: int
  clienteId: int
  clienteNombre: String?  // Opcional
  numeroGuia: String?
  transportadora: String?
  linkPedido: String?
  linkFactura: String?
  estado: String
  fechaCreacion: DateTime
  codigoQR: String?
  entregaConfirmadaCliente: bool
}
```

**`DatosRastreo`**
```dart
{
  numeroGuia: String
  transportadora: String
  estadoActual: String
  checkpoints: List<CheckpointStatus>
  mensajeError: String?
  // ... datos adicionales
}
```

**Encuentra:**
- Definición de estructuras de datos
- Métodos fromJson / toJson
- copyWith para inmutabilidad

---

### 🔹 Configuración y Constantes

#### **`constants.dart`**
**Ruta:** `lib/constants.dart`

Constantes globales de la aplicación:

```dart
// Colores
const Color primaryColor = Color(0xFF2196F3);
const Color secondaryColor = Color(0xFF03A9F4);
const Color accentColor = Color(0xFFFF9800);
const Color successColor = Color(0xFF4CAF50);
const Color warningColor = Color(0xFFFFC107);
const Color errorColor = Color(0xFFF44336);
const Color textColor = Color(0xFF212121);

// Estilos de texto
// Tamaños predefinidos
// Espaciados
```

**Encuentra:**
- Paleta de colores
- Estilos de tipografía
- Tamaños estándar

---

### 🔹 Providers (Gestión de Estado)

#### **`theme_provider.dart`**
**Ruta:** `lib/theme_provider.dart`

Provider para cambio de tema claro/oscuro con:
- Persistencia en SharedPreferences
- Toggle entre modos
- Notificación a widgets listeners

**Encuentra:**
- Lógica de cambio de tema
- Estado del tema actual

---

#### **`language_provider.dart`**
**Ruta:** `lib/language_provider.dart`

Provider para cambio de idioma (Español/Inglés) con:
- Persistencia en SharedPreferences
- Locale configurado
- Notificación a widgets

**Encuentra:**
- Cambio de idioma
- Configuración de Locale

---

### 🔹 Configuración y Ayuda

#### **`settings.dart`**
**Ruta:** `lib/settings.dart`

Pantalla de configuración con:
- Toggle de tema oscuro/claro
- Selector de idioma
- Link a política de privacidad
- Link a ayuda
- Información de la app
- Opción de cerrar sesión

**Encuentra:**
- Uso de Providers
- Navegación a otras pantallas

---

#### **`help.dart`**
**Ruta:** `lib/help.dart`

Centro de ayuda con:
- Preguntas frecuentes (FAQ) expandibles
- Botón de chat de soporte
- Información de contacto

**Encuentra:**
- ExpansionTile para FAQs
- Navegación a HelpChatScreen

---

#### **`help_chat.dart`**
**Ruta:** `lib/help_chat.dart`

Chat de soporte (simulado) con:
- Interfaz de mensajes
- Respuestas automáticas predefinidas
- Scroll automático a nuevos mensajes

**Encuentra:**
- UI de chat
- Lógica de mensajes

---

#### **`privacy_policy.dart`**
**Ruta:** `lib/privacy_policy.dart`

Política de privacidad de la aplicación con:
- Texto completo de privacidad
- Secciones organizadas

**Encuentra:**
- Texto legal

---

### 🔹 Perfil y Cuenta

#### **`profile.dart`**
**Ruta:** `lib/profile.dart`

Perfil del usuario con:
- Información personal (nombre, email, teléfono, ciudad, dirección)
- Botón para cambiar contraseña
- Botón de cerrar sesión

**Encuentra:**
- Visualización de datos del usuario
- Navegación a ChangePasswordScreen

---

#### **`change_password.dart`**
**Ruta:** `lib/change_password.dart`

Cambio de contraseña con:
- Campo de contraseña actual
- Campo de nueva contraseña
- Campo de confirmación
- Validaciones

**Encuentra:**
- Formulario de cambio de contraseña
- Validación de coincidencia

---

### 🔹 Otros

#### **`user_avatar.dart`**
**Ruta:** `lib/user_avatar.dart`

Widget reutilizable que muestra:
- Avatar circular con inicial del usuario
- Indicador de rol (Admin/Vendedor/Cliente)
- Color según rol

**Encuentra:**
- Widget componente
- Lógica de colores por rol

---

#### **`welcome_notification.dart`**
**Ruta:** `lib/welcome_notification.dart`

Pantalla de bienvenida de notificaciones que:
- Solicita permisos de notificaciones push
- Explica los beneficios

**Encuentra:**
- Solicitud de permisos FCM

---

#### **`app_info.dart`**
**Ruta:** `lib/app_info.dart`

Información de la aplicación:
- Versión
- Desarrolladores
- Licencias

**Encuentra:**
- Metadatos de la app

---

#### **`app_localizations.dart`**
**Ruta:** `lib/app_localizations.dart`

Traducciones y localización:
- Textos en español e inglés
- Métodos helper para obtener traducciones

**Encuentra:**
- Sistema de i18n
- Diccionarios de idiomas

---

#### **`activities.dart`** y **`admin_chat.dart`**
**Ruta:** `lib/activities.dart`, `lib/admin_chat.dart`

Pantallas adicionales (posiblemente en desarrollo o futuras funcionalidades).

---

## Flujo de Estados de un Pedido

```
1. pendiente
   ↓
2. recibido
   ↓
3. en_proceso
   ↓
4. facturado
   ↓
5. entregado_transportadora  ← Se genera código QR automáticamente
   ↓
6. en_transito
   ↓
7. entregado_cliente
   ↓
8. confirmado_qr  ← Cliente escanea QR para confirmar recepción
```

---

## Navegación y Rutas

La aplicación usa **Navigator** de Flutter con push/pop para navegación imperativa.

### Rutas Principales

```dart
SplashScreen
  └─> LoginScreen
        ├─> RegisterScreen
        └─> (Post-login según rol)
              ├─> AdminHomeScreen (1pa.dart)
              │     ├─> OrderCreationScreen
              │     ├─> StatusUpdateScreen
              │     └─> OrderDetailScreen
              │
              ├─> VendedorHomeScreen (1pv.dart)
              │     ├─> OrderCreationScreen
              │     ├─> StatusUpdateScreen
              │     └─> OrderDetailScreen
              │
              └─> ClienteHomeScreen (1pc.dart)
                    ├─> OrderDetailScreen
                    ├─> SearchTrackingScreen
                    └─> QRScannerScreen
                          └─> QRConfirmationScreen
```

### Rutas de Configuración

```dart
Cualquier pantalla
  └─> SettingsScreen
        ├─> PrivacyPolicyScreen
        ├─> HelpScreen
        │     └─> HelpChatScreen
        ├─> ProfileScreen
        │     └─> ChangePasswordScreen
        └─> AppInfoScreen
```

---

## Instalación y Ejecución

### Requisitos
- Flutter SDK 3.x
- Android Studio / Xcode
- Conexión a internet (backend en Render)

### Pasos

1. **Clonar el repositorio**
```bash
cd app
```

2. **Instalar dependencias**
```bash
flutter pub get
```

3. **Configurar Firebase**
- Agregar `google-services.json` en `android/app/`
- Agregar `GoogleService-Info.plist` en `ios/Runner/`

4. **Ejecutar la aplicación**
```bash
flutter run
```

---

## Estructura de Base de Datos

### Tablas Principales

**`usuarios`**
- `id` (PK)
- `nombres`
- `email`
- `password` (hashed)
- `rol` (admin/vendedor/cliente)
- `vendedor_asignado_id` (FK) - Solo para clientes
- `ciudad`, `direccion`, `telefono`, etc.

**`pedidos`**
- `id` (PK)
- `numero_pedido` (BUC-2025-XXXX)
- `cliente_id` (FK)
- `numero_guia`
- `transportadora_id` (FK)
- `link_pedido`, `link_factura`
- `estado_actual`
- `codigo_qr`
- `confirmado_qr` (boolean)
- `fecha_creacion`, `updated_at`

**`transportadoras`**
- `id` (PK)
- `nombre` (Copetran, Cotrasmagdalena, Trasmoralar)
- `created_at`, `updated_at`

**`configuracion`**
- `clave` (PK) - Ej: 'contador_pedido'
- `valor` - Ej: '12'

---

## Seguridad

### Autenticación
- JWT con expiración de 30 días
- Tokens almacenados en SharedPreferences (encriptado por el SO)
- Logout automático en errores 401/403

### Autorización
- Filtros a nivel de backend según rol
- Admin: acceso total
- Vendedor: solo sus clientes
- Cliente: solo sus pedidos

### Validaciones
- Frontend: validación de formularios
- Backend: validación de datos y permisos

---

## Créditos

Desarrollado por: **[Tu Nombre/Equipo]**

Proyecto académico - Quinto Semestre 2025-2

---

## Soporte

Para problemas o consultas:
- Email: admin@bucaclinicos.com
- Chat de ayuda dentro de la app
