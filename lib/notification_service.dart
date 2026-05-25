import 'dart:ui';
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
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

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

    await initializeChannels();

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
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);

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
            IOSFlutterLocalNotificationsPlugin
          >()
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
    bool highPriority = true,
  }) async {
    final androidDetails = AndroidNotificationDetails(
      'default_channel',
      'Notificaciones Generales',
      channelDescription:
          'Canal para notificaciones generales de la aplicación',
      importance: highPriority ? Importance.high : Importance.defaultImportance,
      priority: highPriority ? Priority.high : Priority.defaultPriority,
      showWhen: true,
      enableVibration: true,
      playSound: true,
      // Configuraciones adicionales para notificaciones en segundo plano
      enableLights: true,
      ledColor: const Color(0xFF3F51B5),
      ledOnMs: 1000,
      ledOffMs: 500,
      // Permitir que la notificación se muestre incluso si la app está en segundo plano
      visibility: NotificationVisibility.public,
      // Evitar que la notificación sea descartada al tocarla
      autoCancel: true,
      ongoing: false,
      // Categoría para Android
      category: AndroidNotificationCategory.status,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      // Configuraciones adicionales para iOS
      badgeNumber: 1,
      threadIdentifier: 'default',
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(id, title, body, details, payload: payload);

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
    // Usar canal específico para pedidos con alta prioridad
    const androidDetails = AndroidNotificationDetails(
      'orders_channel',
      'Actualizaciones de Pedidos',
      channelDescription: 'Notificaciones sobre el estado de tus pedidos',
      importance: Importance.max,
      priority: Priority.max,
      showWhen: true,
      enableVibration: true,
      playSound: true,
      enableLights: true,
      ledColor: Color(0xFF4CAF50),
      ledOnMs: 1000,
      ledOffMs: 500,
      visibility: NotificationVisibility.public,
      category: AndroidNotificationCategory.status,
      // Hacer que la notificación sea persistente hasta que el usuario la descarte
      autoCancel: true,
      // Agrupar notificaciones de pedidos
      groupKey: 'orders_group',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      badgeNumber: 1,
      threadIdentifier: 'orders',
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      orderId,
      '📦 Actualización de Pedido #$orderId',
      message,
      details,
      payload: 'order_$orderId',
    );

    if (kDebugMode) {
      print('🔔 Notificación de pedido enviada: #$orderId - $status');
    }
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
    } else if (role == 'bodeguero') {
      emoji = '🛍️';
      message = '¡Bienvenido Bodeguero $userName!';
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

  /// Crea un canal de notificación personalizado (Android)
  Future<void> createNotificationChannel({
    required String channelId,
    required String channelName,
    required String channelDescription,
    Importance importance = Importance.high,
  }) async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      final androidPlugin = _notifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();

      if (androidPlugin != null) {
        final channel = AndroidNotificationChannel(
          channelId,
          channelName,
          description: channelDescription,
          importance: importance,
          playSound: true,
          enableVibration: true,
          enableLights: true,
          ledColor: const Color(0xFF3F51B5),
        );

        await androidPlugin.createNotificationChannel(channel);

        if (kDebugMode) {
          print('✅ Canal de notificación creado: $channelName');
        }
      }
    }
  }

  /// Inicializar canales personalizados para diferentes tipos de notificaciones
  Future<void> initializeChannels() async {
    // Canal para actualizaciones de pedidos
    await createNotificationChannel(
      channelId: 'orders_channel',
      channelName: 'Actualizaciones de Pedidos',
      channelDescription: 'Notificaciones sobre el estado de tus pedidos',
      importance: Importance.max,
    );

    // Canal para mensajes y soporte
    await createNotificationChannel(
      channelId: 'messages_channel',
      channelName: 'Mensajes y Soporte',
      channelDescription: 'Notificaciones de mensajes del equipo de soporte',
      importance: Importance.high,
    );

    // Canal para notificaciones generales
    await createNotificationChannel(
      channelId: 'default_channel',
      channelName: 'Notificaciones Generales',
      channelDescription:
          'Canal para notificaciones generales de la aplicación',
      importance: Importance.defaultImportance,
    );

    if (kDebugMode) {
      print('✅ Todos los canales de notificación inicializados');
    }
  }
}
