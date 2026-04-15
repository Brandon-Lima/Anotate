import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config/supabase_config.dart';
import 'screens/login_screen.dart';

const Color colorPrimario = Color(0xFF5D6CC0);
const Color fondoClaro = Color(0xFFF8F9FE);
const Color textoPrincipal = Color(0xFF2D3436);

const Color fondoOscuro = Color(0xFF181C2E);
const Color superficieOscura = Color(0xFF232846);
const Color textoClaro = Color(0xFFF8F9FE);

Future<void> main() async {
  // Necesario porque usaremos await antes de runApp()
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar Supabase
  await Supabase.initialize(
    url: SupabaseConfig.url,
    anonKey: SupabaseConfig.anonKey,
  );

  runApp(const AgendaApp());
}

class AgendaApp extends StatefulWidget {
  const AgendaApp({super.key});

  @override
  State<AgendaApp> createState() => _AgendaAppState();
}

class _AgendaAppState extends State<AgendaApp> {
  ThemeMode _modoTema = ThemeMode.system;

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
        colorScheme: ColorScheme.fromSeed(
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
        colorScheme: ColorScheme.fromSeed(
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
      home: LoginScreen(onThemeChanged: cambiarModoTema),
    );
  }
}