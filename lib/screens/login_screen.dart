import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'package:anotate/screens/home_screen.dart';
import 'package:anotate/screens/crearcuenta_screen.dart';
import 'package:anotate/screens/registro_screen.dart';

class LoginScreen extends StatefulWidget {
  final Function(ThemeMode) onThemeChanged;

  const LoginScreen({super.key, required this.onThemeChanged});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  final _supabase = Supabase.instance.client;

  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // =====================================================
  // LOGIN TRADICIONAL
  // =====================================================

  Future<void> _iniciarSesion() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final AuthResponse res = await _supabase.auth.signInWithPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      if (!mounted) return;

      final user = res.user;

      if (user == null) {
        throw const AuthException('No se pudo iniciar sesión.');
      }

      // CORRECCIÓN: Apuntamos a la nueva tabla 'usuarios'
      final perfil = await _supabase
          .from('usuarios')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (!mounted) return;

      // =========================================
      // PERFIL INCOMPLETO
      // =========================================

      if (perfil == null || perfil['nombre'] == null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) =>
                RegistroScreen(onThemeChanged: widget.onThemeChanged),
          ),
        );
      }
      // =========================================
      // PERFIL COMPLETO
      // =========================================
      else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => HomeScreen(onThemeChanged: widget.onThemeChanged),
          ),
        );
      }
    } on AuthException catch (e) {
      _mostrarError(e.message);
    } catch (e) {
      _mostrarError('Error inesperado: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // =====================================================
  // LOGIN CON GOOGLE
  // =====================================================

  Future<void> _iniciarSesionConGoogle() async {
    setState(() => _isLoading = true);

    try {
      final GoogleSignIn googleSignIn = GoogleSignIn(
        serverClientId:
            '439574462672-j0mh3r588sqq7chubcskh7667nh2arr7.apps.googleusercontent.com',
      );

      await googleSignIn.signOut();

      final googleUser = await googleSignIn.signIn();

      // Usuario canceló login
      if (googleUser == null) {
        if (mounted) {
          setState(() => _isLoading = false);
        }
        return;
      }

      final googleAuth = await googleUser.authentication;

      final idToken = googleAuth.idToken;
      final accessToken = googleAuth.accessToken;

      if (idToken == null) {
        throw const AuthException('No se pudo obtener el ID Token de Google.');
      }

      // Login en Supabase
      final AuthResponse res = await _supabase.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: accessToken,
      );

      if (!mounted) return;

      final user = res.user;

      if (user == null) {
        throw const AuthException('No se pudo autenticar el usuario.');
      }

      // CORRECCIÓN: Apuntamos a la nueva tabla 'usuarios'
      final perfil = await _supabase
          .from('usuarios')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (!mounted) return;

      // =========================================
      // USUARIO NUEVO
      // =========================================

      if (perfil == null || perfil['nombre'] == null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) =>
                RegistroScreen(onThemeChanged: widget.onThemeChanged),
          ),
        );
      }
      // =========================================
      // USUARIO EXISTENTE
      // =========================================
      else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => HomeScreen(onThemeChanged: widget.onThemeChanged),
          ),
        );
      }
    } on AuthException catch (e) {
      _mostrarError(e.message);
    } catch (e) {
      _mostrarError('Error con Google: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // =====================================================
  // MENSAJES ERROR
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
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center( // Centramos el ClipOval para que no intente estirarse
                  child: ClipOval(
                    child: Image.asset(
                      'assets/logo.jpg',
                      height: 120,
                      width: 120,  
                      fit: BoxFit.cover, 
                    ),
                  ),
                ),

                const SizedBox(height: 16), // Espacio entre el logo y el título

                Text(
                  'Anotate',
                  textAlign: TextAlign.center,
                  style: tema.textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: tema.colorScheme.primary,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'Gestiona tu tiempo de forma inteligente',
                  textAlign: TextAlign.center,
                  style: tema.textTheme.bodyMedium?.copyWith(
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 40),

                // EMAIL
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: 'Correo Electrónico',
                    prefixIcon: const Icon(Icons.email_outlined),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Introduce tu correo';
                    }

                    if (!value.contains('@')) {
                      return 'Correo no válido';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // PASSWORD
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Contraseña',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Introduce tu contraseña';
                    }

                    if (value.length < 6) {
                      return 'Debe tener al menos 6 caracteres';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 24),

                // LOGIN NORMAL
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: tema.colorScheme.primary,
                    foregroundColor: tema.colorScheme.onPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _isLoading ? null : _iniciarSesion,
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'Iniciar Sesión',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),

                const SizedBox(height: 12),

                // REGISTRO
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '¿No tienes una cuenta?',
                      style: TextStyle(
                        color: tema.colorScheme.onSurface.withOpacity(0.7),
                        fontSize: 15,
                      ),
                    ),
                    TextButton(
                      onPressed: _isLoading
                          ? null
                          : () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => CrearCuentaScreen(
                                    onThemeChanged: widget.onThemeChanged,
                                  ),
                                ),
                              );
                            },
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      child: Text(
                        'Crea una aquí',
                        style: TextStyle(
                          color: tema.colorScheme.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // DIVISOR
                const Row(
                  children: [
                    Expanded(child: Divider()),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text('O continuar con'),
                    ),
                    Expanded(child: Divider()),
                  ],
                ),

                const SizedBox(height: 24),

                // GOOGLE LOGIN
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: tema.brightness == Brightness.dark
                        ? Colors.white10
                        : Colors.white,
                    foregroundColor: tema.brightness == Brightness.dark
                        ? Colors.white
                        : Colors.black87,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: Colors.grey, width: 0.5),
                    ),
                  ),
                  icon: Image.asset('assets/google.png', height: 24),
                  label: const Text(
                    'Iniciar sesión con Google',
                    style: TextStyle(fontSize: 16),
                  ),
                  onPressed: _isLoading ? null : _iniciarSesionConGoogle,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
