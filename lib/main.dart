import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/dashboard_screen.dart';
import 'services/configuracion_service.dart';
// import 'services/notification_service.dart'; // Temporalmente deshabilitado

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Configurar la orientación
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  
  // Manejo global de errores
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    debugPrint('Flutter Error: ${details.exception}');
  };

  try {
    await ConfiguracionService().init();
    // await NotificationService().init(); // Temporalmente deshabilitado
  } catch (e) {
    debugPrint('Error inicializando servicios: $e');
  }
  
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final ConfiguracionService _configService = ConfiguracionService();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: _configService.temaOscuroNotifier,
      builder: (context, temaOscuro, child) {
        return MaterialApp(
          title: 'Finanzas App',
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.green,
              brightness: temaOscuro ? Brightness.dark : Brightness.light,
            ),
            appBarTheme: AppBarTheme(
              backgroundColor: temaOscuro ? Colors.grey[900] : Colors.green,
              foregroundColor: Colors.white,
              elevation: 4,
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
            ),
            useMaterial3: true,
          ),
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.green,
              brightness: Brightness.dark,
            ),
            appBarTheme: AppBarTheme(
              backgroundColor: Colors.grey[900],
              foregroundColor: Colors.white,
              elevation: 4,
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
            ),
            useMaterial3: true,
          ),
          themeMode: temaOscuro ? ThemeMode.dark : ThemeMode.light,
          home: const DashboardScreen(),
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}