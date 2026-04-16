import 'package:flutter/material.dart';
import 'package:anotate/models/Events.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AddEventoScreen extends StatefulWidget {
  final Event? eventoInicial;

  const AddEventoScreen({super.key, this.eventoInicial});

  @override
  State<AddEventoScreen> createState() => _AddEventoScreenState();
}

class _AddEventoScreenState extends State<AddEventoScreen> {
  late TextEditingController _controladorNombre;
  late TextEditingController _controladorDescripcion;
  bool _cargando = false;

  @override
  void initState() {
    super.initState();
    // Cargamos datos si vienen del eventoInicial
    _controladorNombre = TextEditingController(text: widget.eventoInicial?.tittle ?? '');
    _controladorDescripcion = TextEditingController(text: widget.eventoInicial?.description ?? '');
  }

  @override
  void dispose() {
    _controladorNombre.dispose();
    _controladorDescripcion.dispose();
    super.dispose();
  }

  Future<void> _guardarEvento() async {
    final titulo = _controladorNombre.text.trim();
    final descripcion = _controladorDescripcion.text.trim();

    if (titulo.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('El nombre del evento es obligatorio')),
      );
      return;
    }

    setState(() => _cargando = true);

    try {
      final supabase = Supabase.instance.client;
      final bool esEdicion = widget.eventoInicial != null;

      // Construimos el mapa de datos
      final Map<String, dynamic> datosEvento = {
        'tittle': titulo,
        'description': descripcion,
        'user_id': widget.eventoInicial?.userId ?? 1,
        'is_complete': widget.eventoInicial?.isComplete ?? false,
      };

      if (esEdicion) {
        // En edición, no tocamos created_at ni schedule_at a menos que tengas selectores
        await supabase
            .from('events')
            .update(datosEvento)
            .eq('id', widget.eventoInicial!.id!);
      } else {
        // En creación, añadimos fechas por defecto
        datosEvento['schedule_at'] = DateTime.now().toIso8601String();
        datosEvento['created_at'] = DateTime.now().toIso8601String();
        
        await supabase.from('events').insert(datosEvento);
      }

      if (mounted) Navigator.pop(context, true); 
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al guardar: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool editando = widget.eventoInicial != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(editando ? "Editar Evento" : "Nuevo Evento"),
        backgroundColor: editando ? Colors.blue.shade50 : null,
      ),
      body: SafeArea(
        child: _cargando 
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  if (editando) ...[
                    const Text("Estás editando un evento existente", 
                      style: TextStyle(color: Colors.grey, fontSize: 12)),
                    const SizedBox(height: 10),
                  ],
                  TextField(
                    controller: _controladorNombre,
                    decoration: _inputStyle("Nombre del evento"),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _controladorDescripcion,
                    maxLines: 3,
                    decoration: _inputStyle("Descripción"),
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      icon: Icon(editando ? Icons.save : Icons.cloud_upload),
                      onPressed: _cargando ? null : _guardarEvento,
                      label: Text(editando ? "Actualizar Evento" : "Guardar en la nube"),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
      ),
    );
  }

  InputDecoration _inputStyle(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Theme.of(context).colorScheme.surfaceVariant,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}