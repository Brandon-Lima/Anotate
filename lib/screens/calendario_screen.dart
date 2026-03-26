import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:anotate/screens/add_evento_screen.dart';
import 'package:anotate/models/eventos.dart';
import 'package:anotate/widgets/evento_card.dart';

class CalendarioScreen extends StatefulWidget {
  final Map<DateTime, List<Evento>> eventos;
  final Function(DateTime dia, Evento evento) onAgregarEvento;
  final Function(DateTime dia, int indice, Evento eventoEditado) onEditarEvento;
  final Function(DateTime dia, int indice) onEliminarEvento;
  final DateTime diaSeleccionado;
  final Function(DateTime dia) onCambiarDiaSeleccionado;

  const CalendarioScreen({
    super.key,
    required this.eventos,
    required this.onAgregarEvento,
    required this.onEditarEvento,
    required this.onEliminarEvento,
    required this.diaSeleccionado,
    required this.onCambiarDiaSeleccionado,
  });

  @override
  State<CalendarioScreen> createState() => _CalendarioScreenState();
}

class _CalendarioScreenState extends State<CalendarioScreen> {
  DateTime _diaEnfocado = DateTime.now();

  List<Evento> _obtenerEventosDelDia(DateTime dia) {
    return widget.eventos[DateTime.utc(dia.year, dia.month, dia.day)] ?? [];
  }

  Color _obtenerColorPorTipo(String tipo) {
    switch (tipo) {
      case 'Trabajo':
        return Colors.redAccent;
      case 'Hogar':
        return Colors.greenAccent;
      case 'Escuela':
        return Colors.blueAccent;
      case 'Juego':
        return Colors.deepPurpleAccent;
      case 'Cocina':
        return Colors.amberAccent;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final diaSeleccionado = widget.diaSeleccionado;
    final eventosDelDia = _obtenerEventosDelDia(diaSeleccionado);

    return Scaffold(
      appBar: AppBar(title: const Text('Inicio')),

      body: Column(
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
                ? const Center(child: Text('No hay eventos para este día'))
                : ListView.builder(
                    itemCount: eventosDelDia.length,
                    itemBuilder: (context, indice) {
                      final evento = eventosDelDia[indice];

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          vertical: 6,
                          horizontal: 4,
                        ),
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () async {
                                  final eventoEditado =
                                      await Navigator.push<Evento>(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => AddEventoScreen(
                                            eventoInicial: evento,
                                          ),
                                        ),
                                      );

                                  if (eventoEditado != null) {
                                    widget.onEditarEvento(
                                      diaSeleccionado,
                                      indice,
                                      eventoEditado,
                                    );
                                    setState(() {});
                                  }
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(10.0),
                                  child: EventoCard(
                                    titulo: evento.nombre,
                                    descripcion:
                                        '${evento.tipo}\n${evento.descripcion.split('\n').where((l) => l.trim().isNotEmpty).map((l) => '• $l').join('\n')}',
                                    hora: 'Sin \nHora',
                                    color: _obtenerColorPorTipo(evento.tipo),
                                  ),
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () {
                                widget.onEliminarEvento(
                                  diaSeleccionado,
                                  indice,
                                );
                                setState(() {});
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final nuevoEvento = await Navigator.push<Evento>(
            context,
            MaterialPageRoute(builder: (context) => const AddEventoScreen()),
          );

          if (nuevoEvento != null) {
            widget.onAgregarEvento(diaSeleccionado, nuevoEvento);
            setState(() {});
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
