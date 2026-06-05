import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:anotate/models/evento_modelo.dart'; // Tu modelo

// IMPORTAMOS EL SERVICIO DE NOTIFICACIONES
import 'package:anotate/services/notificaciones_service.dart'; 

class AgregarEventoScreen extends StatefulWidget {
  final DateTime? fechaInicial;

  const AgregarEventoScreen({super.key, this.fechaInicial});

  @override
  State<AgregarEventoScreen> createState() => _AgregarEventoScreenState();
}

class _AgregarEventoScreenState extends State<AgregarEventoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _supabase = Supabase.instance.client;
  bool _isLoading = false;

  final TextEditingController _tituloController = TextEditingController();
  final TextEditingController _descripcionController = TextEditingController();

  late DateTime _fechaInicio;
  late DateTime _fechaFin;
  String _recordatorioSeleccionado = 'notificacion';
  String _colorSeleccionado = '#8C9EFF';
  bool _esPrioritario = false;

  List<Map<String, dynamic>> _categorias = [];
  int? _categoriaSeleccionadaId;

  final List<String> _opcionesRecordatorio = ['ninguno', 'notificacion'];

  final Map<String, bool> _diasRepeticion = {
    'lunes': false,
    'martes': false,
    'miercoles': false,
    'jueves': false,
    'viernes': false,
    'sabado': false,
    'domingo': false,
  };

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
    final ahora = DateTime.now();
    _fechaInicio = widget.fechaInicial ?? ahora;
    _fechaFin = _fechaInicio.add(const Duration(hours: 1));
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
        setState(() {
          _categorias = List<Map<String, dynamic>>.from(response);
        });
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
  // GUARDAR EVENTO
  // ==========================================
  Future<void> _guardarEvento() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('Usuario no autenticado');

      final diasSeleccionados = _diasRepeticion.entries
          .where((entry) => entry.value)
          .map((entry) => entry.key)
          .toList();

      final nuevoEvento = Event(
        userId: userId,
        categoriaId: _categoriaSeleccionadaId,
        tittle: _tituloController.text.trim(),
        description: _descripcionController.text.trim().isEmpty
            ? null
            : _descripcionController.text.trim(),
        isComplete: false,
        fechaInicio: _fechaInicio,
        fechaFin: _fechaFin,
        repetir: diasSeleccionados,
        recordatorio: _recordatorioSeleccionado,
        color: _colorSeleccionado,
        esPrioritario: _esPrioritario,
      );

      // Guardamos en Supabase
      await _supabase.from('eventos').insert(nuevoEvento.toMap());

      // 🚀 ¡AQUÍ ESTÁ EL CAMBIO! 
      // Si el usuario seleccionó 'notificacion', programamos los 3 avisos automáticamente.
      if (_recordatorioSeleccionado == 'notificacion') {
        final int idNumerico = DateTime.now().millisecondsSinceEpoch ~/ 1000;
        
        await NotificacionesService.programarRecordatoriosFijos(
          idEventoPrincipal: idNumerico,
          titulo: _tituloController.text.trim(),
          fechaEvento: _fechaInicio, // Se calcula un día antes, una hora antes y al momento exacto de esta fecha
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Evento guardado exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      }
    } on PostgrestException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error de BD: ${e.message}'),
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
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _formatearFecha(DateTime dt) =>
      "${dt.day}/${dt.month}/${dt.year} - ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nuevo Evento'),
        actions: [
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
            onPressed: _isLoading ? null : _guardarEvento,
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

              DropdownButtonFormField<int>(
                isExpanded: true,
                menuMaxHeight: 200,
                initialValue: _categoriaSeleccionadaId,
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

              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Evento prioritario',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                secondary: const Icon(Icons.star_outline),
                value: _esPrioritario,
                activeThumbColor: Colors.blueAccent,
                onChanged: (bool valor) =>
                    setState(() => _esPrioritario = valor),
              ),
              const Divider(),
              const SizedBox(height: 8),

              const Text(
                'Repetir',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              dynamicDaysWrap(),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                initialValue: _recordatorioSeleccionado,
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

  Widget dynamicDaysWrap() {
    return Wrap(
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
    );
  }
}