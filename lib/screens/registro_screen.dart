import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'package:anotate/screens/home_screen.dart';
import 'package:anotate/screens/login_screen.dart';

class RegistroScreen extends StatefulWidget {
  final Function(ThemeMode) onThemeChanged;

  const RegistroScreen({
    super.key,
    required this.onThemeChanged,
  });

  @override
  State<RegistroScreen> createState() => _RegistroScreenState();
}

class _RegistroScreenState extends State<RegistroScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nombreController = TextEditingController();
  final _apellidoController = TextEditingController();
  final _telefonoController = TextEditingController();

  final _supabase = Supabase.instance.client;

  bool _isLoading = false;

  @override
  void dispose() {
    _nombreController.dispose();
    _apellidoController.dispose();
    _telefonoController.dispose();
    super.dispose();
  }

  // =====================================================
  // GUARDAR PERFIL
  // =====================================================

  Future<void> _guardarPerfil() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final user = _supabase.auth.currentUser;

      if (user == null) {
        _mostrarError('No hay sesión activa.');
        return;
      }

      final nombre = _nombreController.text.trim();
      final apellido = _apellidoController.text.trim();
      final telefono = _telefonoController.text.trim();

      final username =
          '${nombre.toLowerCase()}_${apellido.toLowerCase()}_${DateTime.now().millisecondsSinceEpoch}';

      await _supabase.from('usuarios').upsert({
        'id': user.id,
        'correo': user.email,
        'nombre': nombre,
        'apellido': apellido,
        'telefono': telefono,
        'nombre_usuario': username,
        'estado': 1,
        'actualizado_en': DateTime.now().toIso8601String(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('¡Perfil completado con éxito!')),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => HomeScreen(onThemeChanged: widget.onThemeChanged),
        ),
      );
    } on PostgrestException catch (e) {
      _mostrarError('Error en base de datos: ${e.message}');
    } catch (e) {
      _mostrarError('Ocurrió un error inesperado: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // =====================================================
  // CANCELAR — confirmación y cierre de sesión completo
  // =====================================================

  Future<void> _cancelarRegistro() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Cancelar registro?'),
        content: const Text(
          'Se cerrará la sesión y volverás a la pantalla de inicio. '
          'Puedes volver a intentarlo cuando quieras.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Seguir registrándome'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
            child: const Text('Sí, cancelar'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    setState(() => _isLoading = true);

    try {
      // 1. Cerrar sesión de Google si estaba activa (limpia la caché)
      final googleSignIn = GoogleSignIn();
      if (await googleSignIn.isSignedIn()) {
        await googleSignIn.signOut();
      }

      // 2. Cerrar sesión de Supabase (borra el token local)
      await _supabase.auth.signOut();

      if (!mounted) return;

      // 3. Ir al Login y limpiar todo el stack de navegación
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => LoginScreen(onThemeChanged: widget.onThemeChanged),
        ),
        (route) => false,
      );
    } catch (e) {
      if (mounted) _mostrarError('Error al cancelar: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // =====================================================
  // MENSAJES
  // =====================================================

  void _mostrarError(String mensaje) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje), backgroundColor: Colors.redAccent),
    );
  }

  // =====================================================
  // UI
  // =====================================================

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Completa tu Perfil'),
        automaticallyImplyLeading: false,
        // Botón cancelar en el AppBar
        actions: [
          TextButton.icon(
            onPressed: _isLoading ? null : _cancelarRegistro,
            icon: const Icon(Icons.close, color: Colors.redAccent, size: 18),
            label: const Text(
              'Cancelar',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '¡Ya casi terminamos!',
                  textAlign: TextAlign.center,
                  style: tema.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'Por favor introduce tus datos personales para personalizar tu agenda.',
                  textAlign: TextAlign.center,
                  style: tema.textTheme.bodyMedium?.copyWith(
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 32),

                // NOMBRE
                TextFormField(
                  controller: _nombreController,
                  decoration: InputDecoration(
                    labelText: 'Nombre',
                    prefixIcon: const Icon(Icons.person_outline),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor ingresa tu nombre';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // APELLIDO
                TextFormField(
                  controller: _apellidoController,
                  decoration: InputDecoration(
                    labelText: 'Apellido',
                    prefixIcon: const Icon(Icons.person_outline),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor ingresa tu apellido';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // TELÉFONO
                TextFormField(
                  controller: _telefonoController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: 'Número de Teléfono',
                    prefixIcon: const Icon(Icons.phone_outlined),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor ingresa tu teléfono';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 32),

                // BOTÓN FINALIZAR
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: tema.colorScheme.primary,
                    foregroundColor: tema.colorScheme.onPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _isLoading ? null : _guardarPerfil,
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'Finalizar Registro',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),

                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}