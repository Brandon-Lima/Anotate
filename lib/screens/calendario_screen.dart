import 'package:anotate/screens/add_evento_screen.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:anotate/models/Events.dart';
import 'package:anotate/widgets/evento_card.dart';

class CalendarioScreen extends StatefulWidget {
  final DateTime diaSeleccionado;
  final Function(DateTime dia) onCambiarDiaSeleccionado;

  const CalendarioScreen({
    super.key,
    required this.diaSeleccionado,
    required this.onCambiarDiaSeleccionado,
  });

  @override
  State<CalendarioScreen> createState() => _CalendarioScreenState();
}

class _CalendarioScreenState extends State<CalendarioScreen> {
  final SupabaseClient supabase = Supabase.instance.client;
  DateTime _diaEnfocado = DateTime.now();
  bool _cargando = true;

  List<Event> _todosLosEventos = [];
  Map<DateTime, List<Event>> _eventosAgrupados = {};

  @override
  void initState() {
    super.initState();
    _cargarEventos();
  }

  DateTime _normalizarFecha(DateTime fecha) {
    return DateTime.utc(fecha.year, fecha.month, fecha.day);
  }

  // --- NUEVA FUNCIÓN PARA ELIMINAR ---
  Future<void> _eliminarEvento(int id) async {
    try {
      // 1. Eliminar en Supabase
      await supabase.from('events').delete().eq('id', id);

      // 2. Actualizar UI localmente (opcionalmente puedes llamar a _cargarEventos de nuevo)
      setState(() {
        _todosLosEventos.removeWhere((e) => e.id == id);
        // Regrupar eventos
        final Map<DateTime, List<Event>> mapa = {};
        for (final evento in _todosLosEventos) {
          final fecha = _normalizarFecha(evento.scheduleAt!);
          if (mapa[fecha] == null) mapa[fecha] = [];
          mapa[fecha]!.add(evento);
        }
        _eventosAgrupados = mapa;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Evento eliminado correctamente')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error al eliminar: $e')));
      }
    }
  }

  Future<void> _editarEvento(Event evento) async {
    final resultado = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEventoScreen(eventoInicial: evento),
      ),
    );

    // Si AddEventoScreen devuelve 'true', refrescamos la lista
    if (resultado == true) {
      _cargarEventos();
    }
  }

  Future<void> _cargarEventos() async {
    try {
      setState(() => _cargando = true);
      final response = await supabase.from('events').select();
      final eventos = (response as List)
          .map((item) => Event.fromJson(item as Map<String, dynamic>))
          .toList();

      final Map<DateTime, List<Event>> mapa = {};
      for (final evento in eventos) {
        final fecha = _normalizarFecha(evento.scheduleAt!);
        if (mapa[fecha] == null) mapa[fecha] = [];
        mapa[fecha]!.add(evento);
      }

      setState(() {
        _todosLosEventos = eventos;
        _eventosAgrupados = mapa;
        _cargando = false;
      });
    } catch (e) {
      setState(() => _cargando = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error al cargar eventos: $e')));
    }
  }

  List<Event> _obtenerEventosDelDia(DateTime dia) {
    return _eventosAgrupados[_normalizarFecha(dia)] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    final diaSeleccionado = widget.diaSeleccionado;
    final eventosDelDia = _obtenerEventosDelDia(diaSeleccionado);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inicio'),
        actions: [
          IconButton(
            onPressed: _cargarEventos,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                TableCalendar(
                  locale: 'es_ES',
                  firstDay: DateTime.utc(2020, 1, 1),
                  lastDay: DateTime.utc(2030, 12, 31),
                  focusedDay: _diaEnfocado,
                  selectedDayPredicate: (dia) =>
                      isSameDay(widget.diaSeleccionado, dia),
                  onDaySelected: (nuevoDiaSeleccionado, nuevoDiaEnfocado) {
                    setState(() {
                      _diaEnfocado = nuevoDiaEnfocado;
                    });
                    widget.onCambiarDiaSeleccionado(nuevoDiaSeleccionado);
                  },
                  eventLoader: _obtenerEventosDelDia,
                  headerStyle: const HeaderStyle(formatButtonVisible: false),
                ),
                const SizedBox(height: 5),
                Text(
                  'Eventos',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                Expanded(
                  child: eventosDelDia.isEmpty
                      ? const Center(
                          child: Text('No hay eventos para este día'),
                        )
                      : ListView.builder(
                          itemCount: eventosDelDia.length,
                          itemBuilder: (context, indice) {
                            final evento = eventosDelDia[indice];
                            return Card(
                              margin: const EdgeInsets.symmetric(
                                vertical: 6,
                                horizontal: 8,
                              ),
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Stack(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(12.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        EventoCard(
                                          titulo: evento.tittle!,
                                          descripcion:
                                              evento.description ??
                                              'Sin descripción',
                                          hora:
                                              '${evento.scheduleAt!.hour.toString().padLeft(2, '0')}:${evento.scheduleAt!.minute.toString().padLeft(2, '0')}',
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.primaryContainer,
                                        ),
                                        const Divider(),
                                        Text(
                                          'ID: ${evento.id}',
                                          style: const TextStyle(fontSize: 10),
                                        ),
                                        Text(
                                          'Completado: ${evento.isComplete! ? "Sí" : "No"}',
                                          style: const TextStyle(fontSize: 10),
                                        ),
                                      ],
                                    ),
                                  ),
                                  // --- BOTONES DE ACCIÓN (Top Right) ---
                                  Positioned(
                                    top: 4,
                                    right: 4,
                                    child: Row(
                                      children: [
                                        // BOTÓN EDITAR
                                        IconButton(
                                          icon: const Icon(
                                            Icons.edit,
                                            color: Colors.blueAccent,
                                          ),
                                          onPressed: () =>
                                              _editarEvento(evento),
                                        ),
                                        // BOTÓN ELIMINAR
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete_forever,
                                            color: Colors.redAccent,
                                          ),
                                          onPressed: () =>
                                              _mostrarConfirmacion(evento.id!),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }

  // --- DIÁLOGO DE CONFIRMACIÓN ---
  void _mostrarConfirmacion(int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar evento'),
        content: const Text(
          '¿Estás seguro de que deseas eliminar este evento permanentemente?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(context);
              _eliminarEvento(id);
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}
