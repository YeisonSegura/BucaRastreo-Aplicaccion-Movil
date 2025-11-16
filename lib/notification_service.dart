import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';

/// Servicio para gestionar notificaciones locales
class NotificationService {
  // Singleton pattern
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  /// Inicializa el servicio de notificaciones
  Future<void> initialize() async {
    if (_initialized) return;

    // Configuración para Android
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

    // Configuración para iOS
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    _initialized = true;
    if (kDebugMode) {
      print('✅ NotificationService inicializado');
    }
  }

  /// Se ejecuta cuando el usuario toca una notificación
  void _onNotificationTapped(NotificationResponse response) {
    if (kDebugMode) {
      print('Notificación tocada: ${response.payload}');
    }
    // Aquí puedes navegar a una pantalla específica según el payload
  }

  /// Solicita permisos de notificación al usuario
  /// Retorna true si se concedió el permiso
  Future<bool> requestPermissions() async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      // Android 13+ requiere permiso explícito
      if (await Permission.notification.isDenied) {
        final status = await Permission.notification.request();

        if (kDebugMode) {
          print('📱 Permiso de notificaciones: $status');
        }

        return status.isGranted;
      }
      return true;
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      // iOS siempre requiere permiso
      final granted = await _notifications
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          );

      if (kDebugMode) {
        print('📱 Permiso de notificaciones iOS: $granted');
      }

      return granted ?? false;
    }

    return true;
  }

  /// Verifica si los permisos de notificación están concedidos
  Future<bool> hasPermissions() async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return await Permission.notification.isGranted;
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      final settings = await _notifications
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions();
      return settings ?? false;
    }
    return true;
  }

  /// Muestra una notificación simple
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'default_channel',
      'Notificaciones Generales',
      channelDescription: 'Canal para notificaciones generales de la aplicación',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      id,
      title,
      body,
      details,
      payload: payload,
    );

    if (kDebugMode) {
      print('🔔 Notificación enviada: $title');
    }
  }

  /// Muestra notificación de actualización de pedido
  Future<void> showOrderUpdateNotification({
    required int orderId,
    required String status,
    required String message,
  }) async {
    await showNotification(
      id: orderId,
      title: '📦 Actualización de Pedido #$orderId',
      body: message,
      payload: 'order_$orderId',
    );
  }

  /// Muestra notificación de bienvenida
  Future<void> showWelcomeNotification({
    required String userName,
    required String role,
  }) async {
    String emoji = '👋';
    String message = '¡Bienvenido $userName!';

    if (role == 'admin') {
      emoji = '👨‍💼';
      message = '¡Bienvenido Administrador $userName!';
    } else if (role == 'vendedor') {
      emoji = '🛍️';
      message = '¡Bienvenido Vendedor $userName!';
    }

    await showNotification(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: '$emoji Bucaclínicos',
      body: message,
      payload: 'welcome',
    );
  }

  /// Cancela una notificación específica
  Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  /// Cancela todas las notificaciones
  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  /// Obtiene las notificaciones pendientes
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _notifications.pendingNotificationRequests();
  }
}
