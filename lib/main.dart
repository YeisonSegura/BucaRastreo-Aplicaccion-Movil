import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'login.dart';
import 'splash_screen.dart';
import 'theme_provider.dart';
import 'language_provider.dart';
import 'app_localizations.dart';
import 'notification_service.dart';
import 'auth_service.dart';
import 'fcm_handler.dart';

// Handler para notificaciones cuando la app está CERRADA o en BACKGROUND
// Firebase muestra automáticamente la notificación del campo 'notification',
// por lo que NO debemos crear otra local aquí (evita duplicados).
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  // Solo log — Firebase ya muestra la notificación automáticamente
  if (message.notification != null) {
    print('📩 Notificación background recibida: ${message.notification!.title}');
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar Firebase
  await Firebase.initializeApp();

  // Registrar handler para mensajes en background/terminado
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // Inicializar notificaciones locales
  await NotificationService().initialize();

  // Inicializar autenticación (cargar sesión guardada)
  await AuthService().initialize();

  // Inicializar listeners de FCM para foreground (TODOS los roles)
  FCMHandler.initialize();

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

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<ThemeProvider, LanguageProvider>(
      builder: (context, themeProvider, languageProvider, child) {
        return MaterialApp(
          title: 'Bucaclínicos En Ruta',
          debugShowCheckedModeBanner: false,
          theme: themeProvider.lightTheme,
          darkTheme: themeProvider.darkTheme,
          themeMode: themeProvider.themeMode,
          locale: languageProvider.locale,
          supportedLocales: const [Locale('es'), Locale('en')],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          initialRoute: '/',
          onGenerateRoute: (settings) {
            switch (settings.name) {
              case '/':
                return MaterialPageRoute(
                  builder: (context) => const SplashScreen(),
                  settings: settings,
                );
              case '/login':
                return MaterialPageRoute(
                  builder: (context) => const AuthScreen(),
                );
              default:
                return MaterialPageRoute(
                  builder: (context) => const SplashScreen(),
                );
            }
          },
        );
      },
    );
  }
}