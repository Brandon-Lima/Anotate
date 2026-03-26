import 'package:flutter/material.dart';
import 'package:anotate/models/eventos.dart';
import 'package:anotate/widgets/evento_card.dart';
import 'package:anotate/screens/add_evento_screen.dart';

class ProgresoScreen extends StatefulWidget {
  final Map<DateTime, List<Evento>> eventos;
  final Function(DateTime dia, int indice, bool completado)
  onCambiarEstadoEvento;
  final Function(DateTime dia, int indice, Evento eventoEditado) onEditarEvento;
  final DateTime diaSeleccionado;

  const ProgresoScreen({
    super.key,
    required this.eventos,
    required this.onEditarEvento,
    required this.onCambiarEstadoEvento,
    required this.diaSeleccionado,
  });

  @override
  State<ProgresoScreen> createState() => _ProgresoScreenState();
}

class _ProgresoScreenState extends State<ProgresoScreen> {
  List<Evento> _obtenerEventosDelDiaSeleccionado() {
    final diaNormalizado = DateTime.utc(
      widget.diaSeleccionado.year,
      widget.diaSeleccionado.month,
      widget.diaSeleccionado.day,
    );

    return widget.eventos[diaNormalizado] ?? [];
  }

  Color _colorProgreso(double progreso) {
    if (progreso >= 1.0) return Colors.blue;

    if (progreso >= 0.7) return Colors.green;

    if (progreso >= 0.5) return Colors.amber;

    if (progreso >= 0.3) return Colors.orange;

    if (progreso >= 0.1) return Colors.red;

    return Colors.grey;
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
    final eventos = _obtenerEventosDelDiaSeleccionado();

    final total = eventos.length;
    final completados = eventos.where((e) => e.completado).length;
    final progreso = total == 0 ? 0.0 : completados / total;

    return Scaffold(
      appBar: AppBar(title: const Text("Progreso")),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              margin: const EdgeInsets.symmetric(vertical: 10),
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Progreso del día \n${widget.diaSeleccionado.day}/${widget.diaSeleccionado.month}/${widget.diaSeleccionado.year}",
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),

                    const SizedBox(height: 10),

                    LinearProgressIndicator(
                      value: progreso,
                      minHeight: 8,
                      backgroundColor: Theme.of(
                        context,
                      ).colorScheme.surfaceContainerHighest,
                      color: _colorProgreso(progreso),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: eventos.isEmpty
                  ? const Center(child: Text("No hay eventos para este día"))
                  : ListView.builder(
                      itemCount: eventos.length,
                      itemBuilder: (context, indice) {
                        final evento = eventos[indice];

                        return Card(
                          margin: const EdgeInsets.symmetric(
                            vertical: 6,
                            horizontal: 4,
                          ),
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 6,
                            ),
                            child: Row(
                              children: [
                                Checkbox(
                                  value: evento.completado,
                                  onChanged: (valor) {
                                    widget.onCambiarEstadoEvento(
                                      widget.diaSeleccionado,
                                      indice,
                                      valor ?? false,
                                    );
                                    setState(() {});
                                  },
                                ),

                                Expanded(
                                  child: GestureDetector(
                                    onTap: () async {
                                      final eventoEditado =
                                          await Navigator.push<Evento>(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  AddEventoScreen(
                                                    eventoInicial: evento,
                                                  ),
                                            ),
                                          );

                                      if (eventoEditado != null) {
                                        widget.onEditarEvento(
                                          widget.diaSeleccionado,
                                          indice,
                                          eventoEditado,
                                        );
                                        setState(() {});
                                      }
                                    },
                                    child: EventoCard(
                                      titulo: evento.completado
                                          ? '*${evento.nombre}*'
                                          : evento.nombre,
                                      descripcion:
                                          '${evento.tipo}\n${evento.descripcion.split('\n').where((l) => l.trim().isNotEmpty).map((l) => '• $l').join('\n')}',
                                      hora: 'Sin \nHora',
                                      color: evento.completado
                                          ? _obtenerColorPorTipo(
                                              evento.tipo,
                                            ).withValues(alpha: 0.3)
                                          : _obtenerColorPorTipo(evento.tipo),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
