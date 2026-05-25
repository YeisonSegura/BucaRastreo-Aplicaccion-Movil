import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'notification_service.dart';

class FCMHandler {
  static void initialize() {
    // App ABIERTA: llega la notificación silenciosa, la mostramos nosotros
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (kDebugMode) {
        print('🔔 Notificación recibida con app abierta: ${message.notification?.title}');
      }

      if (message.notification != null) {
        NotificationService().showOrderUpdateNotification(
          orderId: int.tryParse(message.data['pedido_id'] ?? '0') ?? 0,
          status: message.data['estado'] ?? '',
          message: message.notification!.body ?? '',
        );
      }
    });

    // App en BACKGROUND: usuario tocó la notificación
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      if (kDebugMode) {
        print('👆 Usuario tocó notificación desde background');
        print('Data: ${message.data}');
      }
      // Aquí puedes agregar navegación a la pantalla del pedido en el futuro
    });
  }
}