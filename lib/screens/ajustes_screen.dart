import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AjustesScreen extends StatefulWidget {
  final Function(ThemeMode) onThemeChanged;
  final VoidCallback? onDatosActualizados;

  const AjustesScreen({
    super.key,
    required this.onThemeChanged,
    this.onDatosActualizados,
  });

  @override
  State<AjustesScreen> createState() => _AjustesScreenState();
}

class _AjustesScreenState extends State<AjustesScreen> {
  final _supabase = Supabase.instance.client;

  String _nombre = '';
  String _apellido = '';
  String _telefono = '';
  String _correo = '';
  bool _isGoogleUser = false;

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  // ─── CARGAR DATOS ──────────────────────────────────────────────
  Future<void> _cargarDatos() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    final appMetadata = user.appMetadata;
    final providers = appMetadata['providers'] as List<dynamic>? ?? [];
    _isGoogleUser = providers.contains('google');
    _correo = user.email ?? '';

    try {
      final response = await _supabase
          .from('usuarios')
          .select('nombre, apellido, telefono')
          .eq('id', user.id)
          .maybeSingle();

      if (response != null && mounted) {
        setState(() {
          _nombre = response['nombre'] ?? '';
          _apellido = response['apellido'] ?? '';
          _telefono = response['telefono'] ?? '';
        });
      }
    } catch (e) {
      debugPrint('Error cargando ajustes: $e');
    }
  }

  // ─── ACTUALIZAR CAMPO PERFIL ───────────────────────────────────
  Future<void> _actualizarCampoPerfil(String columna, String nuevoValor) async {
    final user = _supabase.auth.currentUser;
    if (user == null || nuevoValor.trim().isEmpty) return;

    try {
      await _supabase
          .from('usuarios')
          .update({columna: nuevoValor.trim()})
          .eq('id', user.id);

      _cargarDatos();
      widget.onDatosActualizados?.call();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Actualizado correctamente')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al actualizar: $e')),
        );
      }
    }
  }

  // ─── ELIMINAR CUENTA ───────────────────────────────────────────
  Future<void> _eliminarCuenta() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar cuenta'),
        content: const Text(
          '¿Estás completamente seguro de que deseas eliminar tu cuenta? '
          'Esta acción borrará todos tus datos y no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    try {
      await _supabase.rpc('eliminar_mi_cuenta');
      await _supabase.auth.signOut();
      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al eliminar cuenta: $e')),
        );
      }
    }
  }

  // ─── FLUJO CAMBIO DE CORREO (OTP) ──────────────────────────────
  Future<void> _iniciarCambioCorreo() async {
    final formKey = GlobalKey<FormState>();
    final emailController = TextEditingController();

    final nuevoCorreo = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nuevo correo'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: emailController,
            decoration: const InputDecoration(hintText: 'Ingresa tu nuevo correo'),
            keyboardType: TextInputType.emailAddress,
            validator: (val) {
              if (val == null || val.isEmpty || !val.contains('@')) {
                return 'Correo inválido';
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(context, emailController.text.trim());
              }
            },
            child: const Text('Enviar OTP'),
          ),
        ],
      ),
    );

    if (nuevoCorreo == null || nuevoCorreo == _correo) return;

    try {
      // 1. Supabase envía OTP al NUEVO correo
      await _supabase.auth.updateUser(UserAttributes(email: nuevoCorreo));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Código enviado a $nuevoCorreo')),
        );
      }

      // 2. Pedir OTP al usuario
      final otp = await _pedirCodigoOTP();
      if (otp == null) return;

      // 3. Verificar OTP para cambio de email
      // 👇 CAMBIO REALIZADO AQUÍ: Se reemplazó 'nuevoCorreo' por '_correo'.
      // Cuando la doble confirmación está apagada, Supabase GoTrue requiere el correo actual 
      // del usuario autenticado para saber a quién verificarle el token del cambio.
      await _supabase.auth.verifyOTP(
        type: OtpType.emailChange,
        email: _correo, 
        token: otp,
      );

      _cargarDatos(); // Recargar para mostrar el nuevo correo reflejado en la UI
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Correo actualizado con éxito')),
        );
      }
    } on AuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.message}')),
        );
      }
    }
  }

  // ─── FLUJO CAMBIO DE CONTRASEÑA (OTP) ──────────────────────────
  Future<void> _iniciarCambioContrasena() async {
    try {
      // 1. Enviar código al correo actual para autorizar el cambio
      await _supabase.auth.resetPasswordForEmail(_correo);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Código de seguridad enviado a $_correo')),
        );
      }

      // 2. Pedir OTP
      final otp = await _pedirCodigoOTP();
      if (otp == null) return;

      // 3. Verificar OTP de recuperación
      await _supabase.auth.verifyOTP(
        type: OtpType.recovery,
        email: _correo,
        token: otp,
      );

      // 4. Si es correcto, pedir la nueva contraseña
      if (mounted) {
        final nuevaContrasena = await _pedirNuevaContrasena();
        if (nuevaContrasena != null) {
          await _supabase.auth.updateUser(UserAttributes(password: nuevaContrasena));
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Contraseña actualizada con éxito')),
            );
          }
        }
      }
    } on AuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.message}')),
        );
      }
    }
  }

  // ─── WIDGETS AUXILIARES PARA OTP Y CONTRASEÑA ──────────────────
  Future<String?> _pedirCodigoOTP() async {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Ingresa el código'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          style: const TextStyle(
            letterSpacing: 6,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
          maxLength: 6,
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Verificar'),
          ),
        ],
      ),
    );
  }

  Future<String?> _pedirNuevaContrasena() async {
    final formKey = GlobalKey<FormState>();
    final controller = TextEditingController();
    bool oculta = true;

    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateModal) {
          return AlertDialog(
            title: const Text('Nueva Contraseña'),
            content: Form(
              key: formKey,
              child: TextFormField(
                controller: controller,
                obscureText: oculta,
                decoration: InputDecoration(
                  hintText: 'Ingresa tu nueva contraseña',
                  suffixIcon: IconButton(
                    icon: Icon(oculta ? Icons.visibility_off : Icons.visibility),
                    onPressed: () => setStateModal(() => oculta = !oculta),
                  ),
                ),
                validator: (val) {
                  if (val == null || val.length < 6) {
                    return 'Mínimo 6 caracteres';
                  }
                  return null;
                },
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    Navigator.pop(context, controller.text);
                  }
                },
                child: const Text('Guardar'),
              ),
            ],
          );
        }
      ),
    );
  }

  // ─── DIÁLOGOS DE EDICIÓN SIMPLE (Nombre, Apellido, Tel) ────────
  void _mostrarDialogoEdicion(String titulo, String valorActual, String columna) {
    final controller = TextEditingController(text: valorActual);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Cambiar $titulo'),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(hintText: 'Ingresa tu nuevo $titulo'),
          keyboardType: columna == 'telefono' ? TextInputType.phone : TextInputType.text,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _actualizarCampoPerfil(columna, controller.text);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  void _mostrarDialogoAdvertenciaGoogle(String accion) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cuenta vinculada'),
        content: Text(
          'Tu cuenta está vinculada a Google. No puedes cambiar tu $accion desde aquí. '
          'Debes hacerlo desde la configuración de tu cuenta de Google.',
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  // ─── UI ────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text("Ajustes")),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- APARIENCIA ---
                Text(
                  "Apariencia",
                  style: tema.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Card(
                  child: ListTile(
                    leading: Icon(
                      tema.brightness == Brightness.dark
                          ? Icons.light_mode
                          : Icons.dark_mode,
                    ),
                    title: const Text("Cambiar tema"),
                    subtitle: const Text("Alternar claro / oscuro"),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      widget.onThemeChanged(
                        tema.brightness == Brightness.dark
                            ? ThemeMode.light
                            : ThemeMode.dark,
                      );
                    },
                  ),
                ),

                const SizedBox(height: 24),

                // --- DATOS PERSONALES ---
                Text(
                  "Datos Personales",
                  style: tema.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.person_outline),
                        title: const Text("Nombre"),
                        subtitle: Text(_nombre.isEmpty ? 'No establecido' : _nombre),
                        trailing: const Icon(Icons.edit, size: 16),
                        onTap: () => _mostrarDialogoEdicion('Nombre', _nombre, 'nombre'),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.badge_outlined),
                        title: const Text("Apellido"),
                        subtitle: Text(_apellido.isEmpty ? 'No establecido' : _apellido),
                        trailing: const Icon(Icons.edit, size: 16),
                        onTap: () => _mostrarDialogoEdicion('Apellido', _apellido, 'apellido'),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.phone_outlined),
                        title: const Text("Teléfono"),
                        subtitle: Text(_telefono.isEmpty ? 'No establecido' : _telefono),
                        trailing: const Icon(Icons.edit, size: 16),
                        onTap: () => _mostrarDialogoEdicion('Teléfono', _telefono, 'telefono'),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // --- SEGURIDAD ---
                Text(
                  "Seguridad",
                  style: tema.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.email_outlined),
                        title: const Text("Cambiar correo"),
                        subtitle: Text(_correo),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () {
                          if (_isGoogleUser) {
                            _mostrarDialogoAdvertenciaGoogle('correo electrónico');
                          } else {
                            _iniciarCambioCorreo();
                          }
                        },
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.lock_outline),
                        title: const Text("Cambiar contraseña"),
                        subtitle: const Text("Recomendado por seguridad"),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () {
                          if (_isGoogleUser) {
                            _mostrarDialogoAdvertenciaGoogle('contraseña');
                          } else {
                            _iniciarCambioContrasena();
                          }
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // --- ZONA DE PELIGRO ---
                Text(
                  "Zona de Peligro",
                  style: tema.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.redAccent,
                  ),
                ),
                const SizedBox(height: 10),
                Card(
                  color: Colors.redAccent.withOpacity(0.05),
                  shape: RoundedRectangleBorder(
                    side: BorderSide(color: Colors.redAccent.withOpacity(0.5)),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.delete_forever, color: Colors.redAccent),
                    title: const Text(
                      "Eliminar cuenta",
                      style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
                    ),
                    subtitle: const Text(
                      "Esta acción es irreversible",
                      style: TextStyle(color: Colors.redAccent),
                    ),
                    onTap: _eliminarCuenta,
                  ),
                ),

                const SizedBox(height: 24),

                // --- ACERCA DE ---
                Text(
                  "Acerca de",
                  style: tema.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Card(
                  child: Column(
                    children: const [
                      ListTile(
                        leading: Icon(Icons.info_outline),
                        title: Text("Aplicación"),
                        trailing: Text("Anotate", style: TextStyle(color: Colors.grey)),
                      ),
                      Divider(height: 1),
                      ListTile(
                        leading: Icon(Icons.numbers),
                        title: Text("Versión"),
                        trailing: Text("1.0.0", style: TextStyle(color: Colors.grey)),
                      ),
                      Divider(height: 1),
                      ListTile(
                        leading: Icon(Icons.privacy_tip_outlined),
                        title: Text("Términos y Privacidad"),
                        trailing: Icon(Icons.open_in_new, size: 16, color: Colors.grey),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}