# 🔔 Sistema de Notificaciones - Bucaclínicos

## ✅ Configuración Completa

Tu app ahora tiene un sistema completo de notificaciones push locales con solicitud de permisos.

## 📱 Cómo Probar en tu Celular

### Paso 1: Compilar e Instalar la App

```bash
# Conecta tu celular por USB y habilita la depuración USB
flutter run
```

### Paso 2: Primera Vez que Abres la App

1. **Abre la app** en tu celular
2. **Inicia sesión** con cualquier usuario (admin, vendedor o cliente)
3. **Te aparecerá un popup** pidiendo permiso para enviar notificaciones:
   - ✅ **Permitir** → Recibirás una notificación de bienvenida inmediatamente
   - ❌ **Denegar** → Podrás activarlas después en Ajustes

### Paso 3: Probar Notificaciones Manualmente

1. Ve a la pantalla **Ajustes** (última pestaña del menú inferior)
2. Toca en **Notificaciones** (primera opción)
3. Verás la sección **"🔔 Probar Notificaciones"** con 3 botones:

   - **📦 Enviar Notificación de Prueba**: Envía una notificación simple
   - **🚚 Simular Actualización de Pedido**: Simula una notificación de pedido
   - **ℹ️ Ver Notificaciones Pendientes**: Muestra cuántas notificaciones hay en cola

## 🎯 ¿Qué Hace Cada Cosa?

### Al Iniciar Sesión:
- Se **solicitan permisos** de notificación automáticamente (solo la primera vez)
- Si aceptas, recibes una **notificación de bienvenida** con tu nombre y rol

### En la Pantalla de Notificaciones:
- Puedes **activar/desactivar** diferentes tipos de notificaciones
- Puedes **probar** si las notificaciones funcionan
- Puedes **verificar** el estado de los permisos

## 🔧 Archivos Modificados/Creados

### Nuevos Archivos:
- `lib/notification_service.dart` - Servicio completo de notificaciones
- `NOTIFICACIONES_README.md` - Este archivo

### Archivos Modificados:
- `pubspec.yaml` - Agregadas dependencias:
  - `flutter_local_notifications: ^18.0.1`
  - `permission_handler: ^11.3.1`

- `android/app/src/main/AndroidManifest.xml` - Agregados permisos:
  - `POST_NOTIFICATIONS` (Android 13+)
  - `VIBRATE`
  - `WAKE_LOCK`

- `lib/main.dart` - Inicialización del servicio de notificaciones

- `lib/login.dart` - Solicitud de permisos al iniciar sesión

- `lib/settings.dart` - Pantalla de prueba de notificaciones

## 📋 Funciones del Servicio de Notificaciones

```dart
final notificationService = NotificationService();

// Solicitar permisos
await notificationService.requestPermissions();

// Verificar si tiene permisos
bool hasPermission = await notificationService.hasPermissions();

// Enviar notificación simple
await notificationService.showNotification(
  id: 1,
  title: 'Título',
  body: 'Mensaje',
  payload: 'datos_opcionales',
);

// Enviar notificación de pedido
await notificationService.showOrderUpdateNotification(
  orderId: 123,
  status: 'En Camino',
  message: 'Tu pedido está en camino',
);

// Enviar notificación de bienvenida
await notificationService.showWelcomeNotification(
  userName: 'Juan',
  role: 'cliente',
);

// Cancelar una notificación
await notificationService.cancelNotification(1);

// Cancelar todas las notificaciones
await notificationService.cancelAllNotifications();

// Ver notificaciones pendientes
List<PendingNotificationRequest> pending =
  await notificationService.getPendingNotifications();
```

## ✅ Error Corregido: Core Library Desugaring

**Error que aparecía:**
```
Dependency ':flutter_local_notifications' requires core library desugaring to be enabled
```

**Solución aplicada:**
Se habilitó el core library desugaring en `android/app/build.gradle.kts`:
- Agregado `isCoreLibraryDesugaringEnabled = true` en compileOptions
- Agregada dependencia `coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")`

Este error ya está **CORREGIDO** ✅

## 🐛 Solución de Problemas

### No aparece el popup de permisos:
- **Android 12 o inferior**: No necesita pedir permisos, las notificaciones funcionan automáticamente
- **Android 13+**: Verifica que tengas los permisos en el AndroidManifest.xml

### Las notificaciones no se muestran:
1. Ve a **Ajustes del Celular** → **Aplicaciones** → **Bucaclínicos**
2. Verifica que las **notificaciones estén habilitadas**
3. Verifica el **nivel de importancia** (debe ser Alto o Urgente)

### El permiso fue denegado:
1. Puedes volver a pedirlo desde **Ajustes** → **Notificaciones**
2. O manualmente en los ajustes del sistema del celular

## 📊 Versiones de Android

- **Android 13+ (API 33+)**: Requiere permiso `POST_NOTIFICATIONS` ✅ Implementado
- **Android 12 y anteriores**: No requiere permiso, funciona automáticamente ✅

## 🎨 Personalización

Puedes personalizar las notificaciones editando `lib/notification_service.dart`:

- **Icono**: Cambia `@mipmap/ic_launcher` por tu icono personalizado
- **Sonido**: Agrega archivos de sonido en `android/app/src/main/res/raw/`
- **Vibración**: Personaliza el patrón de vibración
- **Canal**: Crea canales personalizados para diferentes tipos de notificaciones

## 💡 Próximos Pasos (Opcional)

Si quieres notificaciones **remotas** (desde un servidor):
1. Integra **Firebase Cloud Messaging (FCM)**
2. Configura un backend para enviar notificaciones
3. Usa `firebase_messaging` en lugar de `flutter_local_notifications`

## 🎓 Recursos Adicionales

- [Documentación flutter_local_notifications](https://pub.dev/packages/flutter_local_notifications)
- [Documentación permission_handler](https://pub.dev/packages/permission_handler)
- [Android Notification Best Practices](https://developer.android.com/develop/ui/views/notifications)

---

¡Listo! Ahora tu app tiene notificaciones completamente funcionales 🎉
