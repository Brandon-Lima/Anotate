import 'dart:io';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';

class CamaraGaleria {
  static final _supabase = Supabase.instance.client;

  // ─── Extrae el path relativo desde la URL pública de Supabase ───────────────
  // La URL pública tiene este formato:
  // https://<project>.supabase.co/storage/v1/object/public/avatars/NOMBRE_ARCHIVO
  // Necesitamos solo "NOMBRE_ARCHIVO" para poder borrarlo del bucket.
  static String? _extraerPathArchivo(String? url) {
    if (url == null || url.isEmpty) return null;
    try {
      final uri = Uri.parse(url);
      // pathSegments: ['storage','v1','object','public','avatars','nombre.jpg']
      // El archivo empieza después de 'avatars'
      final idx = uri.pathSegments.indexOf('avatars');
      if (idx == -1 || idx + 1 >= uri.pathSegments.length) return null;
      // Retorna todo lo que viene después de 'avatars' (por si hay subcarpetas)
      return uri.pathSegments.sublist(idx + 1).join('/');
    } catch (e) {
      debugPrint('Error extrayendo path del archivo: $e');
      return null;
    }
  }

  // ─── Menú principal ─────────────────────────────────────────────────────────

  static void mostrarMenu({
    required BuildContext context,
    required String? currentAvatarUrl,
    required Function(bool) onLoadingChanged,
    required Function(String) onFotoActualizada,
    required Function() onFotoEliminada,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (bottomSheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'Foto de perfil',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_rounded, color: Colors.blueAccent),
                title: const Text('Tomar foto con la cámara',
                    style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(bottomSheetContext);
                  _procesarFoto(
                    context: context,
                    origen: ImageSource.camera,
                    currentAvatarUrl: currentAvatarUrl,
                    onLoadingChanged: onLoadingChanged,
                    onFotoActualizada: onFotoActualizada,
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_rounded, color: Colors.blueAccent),
                title: const Text('Elegir de la galería',
                    style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(bottomSheetContext);
                  _procesarFoto(
                    context: context,
                    origen: ImageSource.gallery,
                    currentAvatarUrl: currentAvatarUrl,
                    onLoadingChanged: onLoadingChanged,
                    onFotoActualizada: onFotoActualizada,
                  );
                },
              ),
              if (currentAvatarUrl != null && currentAvatarUrl.isNotEmpty) ...[
                const Divider(color: Colors.grey),
                ListTile(
                  leading: const Icon(Icons.delete_rounded, color: Colors.redAccent),
                  title: const Text(
                    'Eliminar foto actual',
                    style: TextStyle(
                        color: Colors.redAccent, fontWeight: FontWeight.w500),
                  ),
                  onTap: () {
                    Navigator.pop(bottomSheetContext);
                    _eliminarFotoPerfil(
                      context: context,
                      currentAvatarUrl: currentAvatarUrl,
                      onLoadingChanged: onLoadingChanged,
                      onFotoEliminada: onFotoEliminada,
                    );
                  },
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  // ─── Subir nueva foto ────────────────────────────────────────────────────────

  static Future<void> _procesarFoto({
    required BuildContext context,
    required ImageSource origen,
    required String? currentAvatarUrl,
    required Function(bool) onLoadingChanged,
    required Function(String) onFotoActualizada,
  }) async {
    final picker = ImagePicker();

    try {
      final XFile? image = await picker.pickImage(
        source: origen,
        imageQuality: 80,
      );
      if (image == null) return;

      final CroppedFile? croppedFile = await ImageCropper().cropImage(
        sourcePath: image.path,
        aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Recortar Foto',
            toolbarColor: Colors.black,
            statusBarColor: Colors.black,
            toolbarWidgetColor: Colors.white,
            initAspectRatio: CropAspectRatioPreset.square,
            lockAspectRatio: true,
            hideBottomControls: true,
          ),
          IOSUiSettings(
            title: 'Recortar Foto',
            aspectRatioLockEnabled: true,
            resetAspectRatioEnabled: false,
          ),
        ],
      );

      if (croppedFile == null) return;

      onLoadingChanged(true);

      final user = _supabase.auth.currentUser;
      if (user == null) return;

      // ── FIX PRINCIPAL: nombre único con timestamp ──────────────────────────
      // Esto garantiza que SIEMPRE sea un archivo nuevo en el bucket,
      // evitando el caché de la URL pública de Supabase.
      final fileExt = croppedFile.path.split('.').last.toLowerCase();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final newFileName = '${user.id}_avatar_$timestamp.$fileExt';
      final avatarFile = File(croppedFile.path);

      // ── PASO 1: Borramos el archivo viejo ANTES de subir el nuevo ──────────
      // Se hace primero para evitar acumulación en el bucket.
      final oldFilePath = _extraerPathArchivo(currentAvatarUrl);
      if (oldFilePath != null) {
        try {
          await _supabase.storage.from('avatars').remove([oldFilePath]);
          debugPrint('Archivo anterior eliminado del bucket: $oldFilePath');
        } catch (e) {
          // No es crítico si falla, continuamos con la subida
          debugPrint('No se pudo eliminar archivo anterior: $e');
        }
      }

      // ── PASO 2: Subimos el nuevo archivo con nombre único ──────────────────
      await _supabase.storage.from('avatars').upload(
            newFileName,
            avatarFile,
            fileOptions: FileOptions(
              upsert: false, 
              contentType: 'image/$fileExt',
            ),
          );

      // ── PASO 3: Obtenemos la nueva URL pública ─────────────────────────────
      // Como el nombre es único, la URL siempre es diferente → sin caché.
      final publicUrl =
          _supabase.storage.from('avatars').getPublicUrl(newFileName);

      // ── PASO 4: Actualizamos la base de datos ──────────────────────────────
      await _supabase
          .from('usuarios')
          .update({'avatar_url': publicUrl}).eq('id', user.id);

      onFotoActualizada(publicUrl);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Foto de perfil actualizada con éxito'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      debugPrint('Error actualizando foto: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al actualizar foto: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      onLoadingChanged(false);
    }
  }

  // ─── Eliminar foto ───────────────────────────────────────────────────────────

  static Future<void> _eliminarFotoPerfil({
    required BuildContext context,
    required String? currentAvatarUrl,
    required Function(bool) onLoadingChanged,
    required Function() onFotoEliminada,
  }) async {
    onLoadingChanged(true);
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      // ── PASO 1: Ponemos avatar_url en NULL en la base de datos ─────────────
      await _supabase
          .from('usuarios')
          .update({'avatar_url': null}).eq('id', user.id);

      // ── PASO 2: Borramos el archivo físico del bucket ──────────────────────
      final oldFilePath = _extraerPathArchivo(currentAvatarUrl);
      if (oldFilePath != null) {
        await _supabase.storage.from('avatars').remove([oldFilePath]);
        debugPrint('Archivo eliminado permanentemente del bucket: $oldFilePath');
      }

      onFotoEliminada();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Foto de perfil eliminada correctamente'),
          ),
        );
      }
    } catch (e) {
      debugPrint('Error al eliminar foto: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al eliminar la foto: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      onLoadingChanged(false);
    }
  }
}