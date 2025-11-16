import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'login.dart';
import 'register.dart';
import 'splash_screen.dart';
import 'theme_provider.dart';
import 'language_provider.dart';
import 'app_localizations.dart';
import 'notification_service.dart';
import 'auth_service.dart';

void main() async {
  // Asegurar que Flutter esté inicializado
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar el servicio de notificaciones
  await NotificationService().initialize();

  // Inicializar el servicio de autenticación (cargar sesión guardada)
  await AuthService().initialize();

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

          // Configuración de TEMA
          theme: themeProvider.lightTheme,
          darkTheme: themeProvider.darkTheme,
          themeMode: themeProvider.themeMode,

          // Configuración de IDIOMA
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
              case '/register':
                return MaterialPageRoute(
                  builder: (context) => const RegisterScreen(),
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
