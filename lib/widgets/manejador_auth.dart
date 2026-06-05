import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:anotate/screens/login_screen.dart';
import 'package:anotate/screens/home_screen.dart';
import 'package:anotate/screens/registro_screen.dart';

class AuthWrapper extends StatefulWidget {
  final Function(ThemeMode) onThemeChanged;

  const AuthWrapper({
    super.key,
    required this.onThemeChanged,
  });

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  final _supabase = Supabase.instance.client;

  Future<Widget> _obtenerPantallaInicial() async {
    final session = _supabase.auth.currentSession;

    // NO autenticado
    if (session == null) {
      return LoginScreen(
        onThemeChanged: widget.onThemeChanged,
      );
    }

    final user = session.user;

    // CORRECCIÓN: Apuntamos a la nueva tabla 'usuarios'
    final perfil = await _supabase
        .from('usuarios')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    // Perfil inexistente o incompleto
    if (perfil == null || perfil['nombre'] == null) {
      return RegistroScreen(
        onThemeChanged: widget.onThemeChanged,
      );
    }

    // Perfil completo
    return HomeScreen(
      onThemeChanged: widget.onThemeChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Widget>(
      future: _obtenerPantallaInicial(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

          return snapshot.data!;
      },
    );
  }
}