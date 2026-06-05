import 'package:flutter/material.dart';
import 'package:anotate/widgets/navbar.dart';
import 'package:anotate/screens/calendario_screen.dart';
import 'package:anotate/screens/progreso_screen.dart';
import 'package:anotate/screens/usuario_screen.dart';
import 'package:anotate/screens/ajustes_screen.dart';

class HomeScreen extends StatefulWidget {
  final Function(ThemeMode) onThemeChanged;

  const HomeScreen({super.key, required this.onThemeChanged});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  // GlobalKey para acceder al State de UsuarioScreen y recargar sus datos
  final GlobalKey<UsuarioScreenState> _usuarioKey =
      GlobalKey<UsuarioScreenState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          CalendarioScreen(),
          ProgresoScreen(),
          UsuarioScreen(
            key: _usuarioKey,
            onThemeChanged: widget.onThemeChanged,
          ),
          AjustesScreen(
            onThemeChanged: widget.onThemeChanged,
            // Cuando Ajustes actualiza un dato, recarga UsuarioScreen
            onDatosActualizados: () {
              _usuarioKey.currentState?.cargarDatosUsuario();
            },
          ),
        ],
      ),
      bottomNavigationBar: CustomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
        },
      ),
    );
  }
}