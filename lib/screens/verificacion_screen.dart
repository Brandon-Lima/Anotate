import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:anotate/screens/registro_screen.dart';

class VerificacionScreen extends StatefulWidget {
  final String email;
  final String password;
  final Function(ThemeMode) onThemeChanged;

  const VerificacionScreen({
    super.key,
    required this.email,
    required this.password,
    required this.onThemeChanged,
  });

  @override
  State<VerificacionScreen> createState() => _VerificacionScreenState();
}

class _VerificacionScreenState extends State<VerificacionScreen> {
  final _codigoController = TextEditingController();

  final _supabase = Supabase.instance.client;

  bool _isLoading = false;

  @override
  void dispose() {
    _codigoController.dispose();
    super.dispose();
  }

  Future<void> _verificarCodigo() async {
    final codigo = _codigoController.text.trim();
    if (codigo.isEmpty || codigo.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Introduce el código de 6 dígitos')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 1. Verificar OTP — aquí es cuando Supabase crea la sesión/usuario
      final AuthResponse res = await _supabase.auth.verifyOTP(
        email: widget.email,
        token: codigo,
        type: OtpType.email, // ← cambia de OtpType.signup a OtpType.email
      );

      if (res.session != null) {
        // 2. Ahora sí guardar la contraseña (el usuario ya existe y está autenticado)
        await _supabase.auth.updateUser(
          UserAttributes(password: widget.password),
        );

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('¡Correo verificado con éxito!'),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) =>
                RegistroScreen(onThemeChanged: widget.onThemeChanged),
          ),
          (route) => false,
        );
      }
    } on AuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.message}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error inesperado: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verificar Correo')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(
              Icons.mark_email_read_outlined,
              size: 80,
              color: Color(0xFF5D6CC0),
            ),

            const SizedBox(height: 24),

            Text(
              'Hemos enviado un código de 6 dígitos a:\n${widget.email}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 32),

            TextField(
              controller: _codigoController,
              keyboardType: TextInputType.number,
              maxLength: 6,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 24, letterSpacing: 8.0),
              decoration: InputDecoration(
                hintText: '000000',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 24),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _isLoading ? null : _verificarCodigo,
              child: _isLoading
                  ? const CircularProgressIndicator()
                  : const Text('Verificar', style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }
}
