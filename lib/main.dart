import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/services.dart';

import 'package:anotate/config/database.dart';
import 'package:anotate/screens/login_screen.dart'; 
import 'package:anotate/widgets/manejador_auth.dart';

//  IMPORTANTE: Asegúrate de que esta ruta coincida con donde guardaste el archivo
import 'package:anotate/services/notificaciones_service.dart'; 

const Color colorPrimario = Color(0xFF5D6CC0);
const Color fondoClaro = Color(0xFFF8F9FE);
const Color textoPrincipal = Color(0xFF2D3436);

const Color fondoOscuro = Color(0xFF181C2E);
const Color superficieOscura = Color(0xFF232846);
const Color textoClaro = Color(0xFFF8F9FE);

Future<void> main() async {
  // Necesario porque usaremos await antes de runApp()
  WidgetsFlutterBinding.ensureInitialized();

  //  AQUÍ ENCENDEMOS LAS NOTIFICACIONES
  await NotificacionesService.inicializar();

  // Inicializar Supabase
  await Supabase.initialize(
    url: SupabaseConfig.url,
    anonKey: SupabaseConfig.anonKey,
  );

  // Bloquea la rotación a solo vertical
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const AgendaApp());
}

class AgendaApp extends StatefulWidget {
  const AgendaApp({super.key});

  @override
  State<AgendaApp> createState() => _AgendaAppState();
}

class _AgendaAppState extends State<AgendaApp> {
  ThemeMode _modoTema = ThemeMode.system;
  StreamSubscription<AuthState>? _authSubscription;

  @override
  void initState() {
    super.initState();
    _configurarRegistroSesiones();
  }

  //  AQUÍ ESTÁ LA MAGIA: Registramos en BD cuando el usuario inicia sesión
  void _configurarRegistroSesiones() {
    _authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen((data) async {
      final AuthChangeEvent event = data.event;
      final Session? session = data.session;

      if (event == AuthChangeEvent.signedIn && session != null) {
        try {
          await Supabase.instance.client.from('registro_sesiones').insert({
            'usuario_id': session.user.id,
            'exitoso': true,
            'agente_usuario': 'Aplicación Móvil - Anotate Flutter', 
          });
          debugPrint('¡Sesión registrada con éxito en la base de datos!');
        } catch (e) {
          debugPrint('Error al registrar el inicio de sesión: $e');
        }
      }
    });
  }

  @override
  void dispose() {
    // Es buena práctica cancelar la suscripción al cerrar la app
    _authSubscription?.cancel();
    super.dispose();
  }

  void cambiarModoTema(ThemeMode nuevoModo) {
    setState(() {
      _modoTema = nuevoModo;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Anotate",
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('es')],
      theme: ThemeData(
        useMaterial3: true,
        colorScheme:
            ColorScheme.fromSeed(
              seedColor: colorPrimario,
              brightness: Brightness.light,
            ).copyWith(
              primary: colorPrimario,
              surface: fondoClaro,
              onSurface: textoPrincipal,
              onPrimary: Colors.white,
            ),
        scaffoldBackgroundColor: fondoClaro,
        appBarTheme: const AppBarTheme(
          backgroundColor: fondoClaro,
          foregroundColor: textoPrincipal,
          elevation: 0,
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: textoPrincipal),
          bodyMedium: TextStyle(color: textoPrincipal),
          titleLarge: TextStyle(color: textoPrincipal),
          headlineSmall: TextStyle(color: textoPrincipal),
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme:
            ColorScheme.fromSeed(
              seedColor: colorPrimario,
              brightness: Brightness.dark,
            ).copyWith(
              primary: colorPrimario,
              surface: fondoOscuro,
              surfaceContainerHighest: superficieOscura,
              onSurface: textoClaro,
              onPrimary: Colors.white,
            ),
        scaffoldBackgroundColor: fondoOscuro,
        appBarTheme: const AppBarTheme(
          backgroundColor: fondoOscuro,
          foregroundColor: textoClaro,
          elevation: 0,
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: textoClaro),
          bodyMedium: TextStyle(color: textoClaro),
          titleLarge: TextStyle(color: textoClaro),
          headlineSmall: TextStyle(color: textoClaro),
        ),
      ),
      themeMode: _modoTema,
      home: AuthWrapper(onThemeChanged: cambiarModoTema),
      routes: {
        '/login': (context) => LoginScreen(onThemeChanged: cambiarModoTema),
      },
    );
  }
}