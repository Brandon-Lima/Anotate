import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:anotate/models/evento_modelo.dart';

class EditarEventoScreen extends StatefulWidget {
  final Event evento;

  const EditarEventoScreen({super.key, required this.evento});

  @override
  State<EditarEventoScreen> createState() => _EditarEventoScreenState();
}

class _EditarEventoScreenState extends State<EditarEventoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _supabase = Supabase.instance.client;
  bool _isLoading = false;
  bool _isDeleting = false;

  late TextEditingController _tituloController;
  late TextEditingController _descripcionController;

  late DateTime _fechaInicio;
  late DateTime _fechaFin;
  late String _colorSeleccionado;
  late bool _esPrioritario;
  late bool _completado;
  late String _recordatorioSeleccionado;
  int? _categoriaSeleccionadaId;

  List<Map<String, dynamic>> _categorias = [];

  final Map<String, bool> _diasRepeticion = {
    'lunes': false,
    'martes': false,
    'miercoles': false,
    'jueves': false,
    'viernes': false,
    'sabado': false,
    'domingo': false,
  };

  final List<String> _opcionesRecordatorio = ['ninguno', 'notificacion'];
  final List<String> _colores = [
    '#8C9EFF',
    '#FF8A80',
    '#FFD180',
    '#B9F6CA',
    '#EA80FC',
    '#FFFF8D',
  ];

  @override
  void initState() {
    super.initState();
    final ev = widget.evento;

    _tituloController = TextEditingController(text: ev.tittle ?? '');
    _descripcionController = TextEditingController(text: ev.description ?? '');

    _fechaInicio = ev.fechaInicio ?? DateTime.now();
    _fechaFin = ev.fechaFin ?? _fechaInicio.add(const Duration(hours: 1));
    _colorSeleccionado = ev.color ?? '#8C9EFF';
    _esPrioritario = ev.esPrioritario ?? false;
    _completado = ev.isComplete ?? false;
    _categoriaSeleccionadaId = ev.categoriaId;

    _recordatorioSeleccionado = _opcionesRecordatorio.contains(ev.recordatorio)
        ? ev.recordatorio!
        : 'ninguno';

    if (ev.repetir != null) {
      for (final dia in ev.repetir!) {
        if (_diasRepeticion.containsKey(dia)) _diasRepeticion[dia] = true;
      }
    }

    _cargarCategorias();
    _solicitarPermisosNotificacion();
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }

  // ==========================================
  // PERMISOS DE NOTIFICACIÓN
  // ==========================================
  Future<void> _solicitarPermisosNotificacion() async {
    if (await Permission.notification.isDenied) {
      await Permission.notification.request();
    }
  }

  // ==========================================
  // CARGAR CATEGORÍAS (TABLA FIJA GLOBAL)
  // ==========================================
  Future<void> _cargarCategorias() async {
    try {
      final response = await _supabase
          .from('categorias')
          .select('id, nombre')
          .eq('estado', 1)
          .order('id', ascending: true);

      if (mounted) {
        setState(() => _categorias = List<Map<String, dynamic>>.from(response));
      }
    } catch (e) {
      debugPrint('Error al cargar categorías: $e');
    }
  }

  // ==========================================
  // SELECCIONAR FECHA Y HORA
  // ==========================================
  Future<void> _seleccionarFechaHora(
    BuildContext context,
    bool esInicio,
  ) async {
    final DateTime fechaActual = esInicio ? _fechaInicio : _fechaFin;

    final DateTime? fechaSeleccionada = await showDatePicker(
      context: context,
      initialDate: fechaActual,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (fechaSeleccionada == null) return;

    if (!context.mounted) return;
    final TimeOfDay? horaSeleccionada = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(fechaActual),
    );
    if (horaSeleccionada == null) return;

    final DateTime fechaYHora = DateTime(
      fechaSeleccionada.year,
      fechaSeleccionada.month,
      fechaSeleccionada.day,
      horaSeleccionada.hour,
      horaSeleccionada.minute,
    );

    setState(() {
      if (esInicio) {
        _fechaInicio = fechaYHora;
        if (_fechaFin.isBefore(_fechaInicio)) {
          _fechaFin = _fechaInicio.add(const Duration(hours: 1));
        }
      } else {
        _fechaFin = fechaYHora;
      }
    });
  }

  // ==========================================
  // ACTUALIZAR EVENTO
  // ==========================================
  Future<void> _actualizarEvento() async {
    if (!_formKey.currentState!.validate()) return;
    if (widget.evento.id == null) return;

    setState(() => _isLoading = true);

    try {
      final diasSeleccionados = _diasRepeticion.entries
          .where((e) => e.value)
          .map((e) => e.key)
          .toList();

      final eventoActualizado = Event(
        id: widget.evento.id,
        userId: widget.evento.userId,
        categoriaId: _categoriaSeleccionadaId,
        tittle: _tituloController.text.trim(),
        description: _descripcionController.text.trim().isEmpty
            ? null
            : _descripcionController.text.trim(),
        isComplete: _completado,
        fechaInicio: _fechaInicio,
        fechaFin: _fechaFin,
        repetir: diasSeleccionados,
        recordatorio: _recordatorioSeleccionado,
        color: _colorSeleccionado,
        esPrioritario: _esPrioritario,
      );

      await _supabase
          .from('eventos')
          .update(eventoActualizado.toMap())
          .eq('id', widget.evento.id!);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Evento actualizado'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al actualizar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ==========================================
  // ELIMINAR EVENTO
  // ==========================================
  Future<void> _eliminarEvento() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar evento'),
        content: const Text(
          '¿Estás seguro de que deseas eliminar este evento?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmar != true || widget.evento.id == null) return;

    setState(() => _isDeleting = true);
    try {
      await _supabase.from('eventos').delete().eq('id', widget.evento.id!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Evento eliminado'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al eliminar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  String _formatearFecha(DateTime dt) =>
      "${dt.day}/${dt.month}/${dt.year} - ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar Evento'),
        actions: [
          IconButton(
            icon: _isDeleting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.red,
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: _isDeleting || _isLoading ? null : _eliminarEvento,
          ),
          IconButton(
            icon: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.check),
            onPressed: _isLoading || _isDeleting ? null : _actualizarEvento,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- ESTADO (COMPLETADO) ---
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  _completado ? 'Evento completado' : 'Marcar como completado',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _completado ? Colors.green : null,
                  ),
                ),
                value: _completado,
                activeColor: Colors.green,
                onChanged: (bool? valor) =>
                    setState(() => _completado = valor ?? false),
              ),
              const Divider(),
              const SizedBox(height: 8),

              // --- TÍTULO ---
              TextFormField(
                controller: _tituloController,
                decoration: const InputDecoration(
                  labelText: 'Título del evento',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.title),
                ),
                validator: (value) => value == null || value.isEmpty
                    ? 'El título es obligatorio'
                    : null,
              ),
              const SizedBox(height: 16),

              // --- DESCRIPCIÓN ---
              TextFormField(
                controller: _descripcionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Descripción (opcional)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.notes),
                ),
              ),
              const SizedBox(height: 16),

              // --- CATEGORÍA ---
              DropdownButtonFormField<int>(
                isExpanded: true,
                value: _categoriaSeleccionadaId,
                menuMaxHeight: 200, // aprox. 5 ítems visibles antes de scroll
                decoration: const InputDecoration(
                  labelText: 'Categoría (opcional)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                ),
                items: _categorias
                    .map(
                      (cat) => DropdownMenuItem<int>(
                        value: cat['id'] as int,
                        child: Text(cat['nombre']),
                      ),
                    )
                    .toList(),
                onChanged: (int? valor) =>
                    setState(() => _categoriaSeleccionadaId = valor),
              ),

              // --- FECHAS ---
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.access_time),
                title: const Text('Desde'),
                subtitle: Text(_formatearFecha(_fechaInicio)),
                onTap: () => _seleccionarFechaHora(context, true),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.access_time_filled),
                title: const Text('Hasta'),
                subtitle: Text(_formatearFecha(_fechaFin)),
                onTap: () => _seleccionarFechaHora(context, false),
              ),
              const Divider(),
              const SizedBox(height: 8),

              // --- PRIORITARIO ---
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Evento prioritario',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                secondary: const Icon(Icons.star_outline),
                value: _esPrioritario,
                activeColor: Colors.blueAccent,
                onChanged: (bool valor) =>
                    setState(() => _esPrioritario = valor),
              ),
              const Divider(),
              const SizedBox(height: 8),

              // --- REPETICIÓN ---
              const Text(
                'Repetir',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8.0,
                children: _diasRepeticion.keys.map((String dia) {
                  return FilterChip(
                    label: Text(dia.substring(0, 3).toUpperCase()),
                    selected: _diasRepeticion[dia]!,
                    selectedColor: Colors.blueAccent.withOpacity(0.3),
                    checkmarkColor: Colors.blueAccent,
                    onSelected: (bool seleccionado) =>
                        setState(() => _diasRepeticion[dia] = seleccionado),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // --- RECORDATORIO ---
              DropdownButtonFormField<String>(
                value: _recordatorioSeleccionado,
                decoration: const InputDecoration(
                  labelText: 'Recordatorio',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.notifications),
                ),
                items: _opcionesRecordatorio
                    .map(
                      (String rec) => DropdownMenuItem(
                        value: rec,
                        child: Text(rec.toUpperCase()),
                      ),
                    )
                    .toList(),
                onChanged: (String? valor) =>
                    setState(() => _recordatorioSeleccionado = valor!),
              ),
              const SizedBox(height: 24),

              // --- COLOR ---
              const Text(
                'Color del evento',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12.0,
                children: _colores.map((String hex) {
                  final Color color = Color(
                    int.parse(hex.replaceFirst('#', '0xFF')),
                  );
                  final bool seleccionado = _colorSeleccionado == hex;

                  return GestureDetector(
                    onTap: () => setState(() => _colorSeleccionado = hex),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: seleccionado
                            ? Border.all(color: Colors.white, width: 3)
                            : null,
                        boxShadow: seleccionado
                            ? [
                                BoxShadow(
                                  color: color.withOpacity(0.5),
                                  blurRadius: 8,
                                  spreadRadius: 2,
                                ),
                              ]
                            : null,
                      ),
                      child: seleccionado
                          ? const Icon(Icons.check, color: Colors.black54)
                          : null,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
