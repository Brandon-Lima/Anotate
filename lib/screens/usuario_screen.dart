import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:anotate/widgets/camara_galeria.dart';

class UsuarioScreen extends StatefulWidget {
  final Function(ThemeMode) onThemeChanged;

  const UsuarioScreen({super.key, required this.onThemeChanged});

  @override
  // State público para que GlobalKey pueda accederlo desde HomeScreen
  UsuarioScreenState createState() => UsuarioScreenState();
}

class UsuarioScreenState extends State<UsuarioScreen> {
  final _supabase = Supabase.instance.client;

  bool _isLoading = true;
  String? _nombre;
  String? _apellido;
  String? _telefono;
  String? _correo;
  String? _avatarUrl;

  @override
  void initState() {
    super.initState();
    cargarDatosUsuario();
  }

  // ─── OBTENER DATOS DEL USUARIO ──────────────────────────────────────────────
  // Método público (sin _) para que HomeScreen lo llame vía GlobalKey
  Future<void> cargarDatosUsuario() async {
    setState(() => _isLoading = true);
    try {
      final user = _supabase.auth.currentUser;
      if (user != null) {
        _correo = user.email;

        final response = await _supabase
            .from('usuarios')
            .select()
            .eq('id', user.id)
            .maybeSingle();

        if (response != null) {
          _nombre = response['nombre'];
          _apellido = response['apellido'];
          _telefono = response['telefono'];
          _avatarUrl = response['avatar_url'];
        }
      }
    } catch (e) {
      debugPrint('Error al cargar perfil: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // ─── CERRAR SESIÓN ──────────────────────────────────────────────────────────
  Future<void> _cerrarSesion() async {
    try {
      await _supabase.auth.signOut();
      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
      }
    } catch (e) {
      debugPrint('Error al cerrar sesión: $e');
    }
  }

  // ─── UI ─────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    if (_isLoading) {
      return Scaffold(
        backgroundColor: tema.scaffoldBackgroundColor,
        body: Center(
          child: CircularProgressIndicator(color: tema.colorScheme.primary),
        ),
      );
    }

    return Scaffold(
      backgroundColor: tema.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
          'Mi Perfil',
          style: TextStyle(
            color: tema.colorScheme.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            GestureDetector(
              onTap: () {
                CamaraGaleria.mostrarMenu(
                  context: context,
                  currentAvatarUrl: _avatarUrl,
                  onLoadingChanged: (loading) {
                    if (mounted) setState(() => _isLoading = loading);
                  },
                  onFotoActualizada: (newUrl) {
                    if (mounted) setState(() => _avatarUrl = newUrl);
                  },
                  onFotoEliminada: () {
                    if (mounted) setState(() => _avatarUrl = null);
                  },
                );
              },
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: tema.cardColor,
                    backgroundImage:
                        _avatarUrl != null ? NetworkImage(_avatarUrl!) : null,
                    child: _avatarUrl == null
                        ? Icon(
                            Icons.person,
                            size: 60,
                            color: tema.iconTheme.color?.withOpacity(0.5),
                          )
                        : null,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: tema.colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(8),
                    child: Icon(
                      Icons.camera_alt,
                      color: tema.colorScheme.onPrimary,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            _buildInfoTile(Icons.person_outline, 'Nombre',
                _nombre ?? 'No especificado', tema),
            _buildInfoTile(Icons.badge_outlined, 'Apellido',
                _apellido ?? 'No especificado', tema),
            _buildInfoTile(Icons.phone_outlined, 'Teléfono',
                _telefono ?? 'No especificado', tema),
            _buildInfoTile(Icons.email_outlined, 'Correo',
                _correo ?? 'No disponible', tema),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent.withOpacity(0.1),
                  foregroundColor: Colors.redAccent,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: Colors.redAccent),
                  ),
                  elevation: 0,
                ),
                icon: const Icon(Icons.logout),
                label: const Text('Cerrar Sesión',
                    style: TextStyle(fontSize: 16)),
                onPressed: _cerrarSesion,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoTile(
      IconData icon, String title, String value, ThemeData tema) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Container(
        decoration: BoxDecoration(
          color: tema.cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: tema.dividerColor.withOpacity(0.1)),
        ),
        child: ListTile(
          leading: Icon(icon, color: tema.colorScheme.primary),
          title: Text(
            title,
            style: TextStyle(
                color: tema.textTheme.bodySmall?.color, fontSize: 12),
          ),
          subtitle: Text(
            value,
            style: TextStyle(
              color: tema.textTheme.bodyLarge?.color,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}