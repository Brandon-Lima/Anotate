import 'package:flutter/material.dart';
import 'screens/login_screen.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

const Color colorPrimario = Color(0xFF5D6CC0);
const Color fondoClaro = Color(0xFFF8F9FE);
const Color textoPrincipal = Color(0xFF2D3436);

const Color fondoOscuro = Color(0xFF181C2E);
const Color superficieOscura = Color(0xFF232846);
const Color textoClaro = Color(0xFFF8F9FE);

void main() {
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

      // Tema claro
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

      // Modo del tema (claro, oscuro o sistema)
      themeMode: _modoTema,

      home: LoginScreen(onThemeChanged: cambiarModoTema),
    );
  }
}
