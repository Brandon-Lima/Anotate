import 'package:flutter/material.dart';
import 'package:anotate/models/evento_modelo.dart';

class EventoCard extends StatelessWidget {
  final Event evento;
  final String? categoriaNombre; // <-- NUEVO: Para recibir el nombre de la categoría
  final VoidCallback onTap;
  final ValueChanged<bool?> onToggleComplete;

  const EventoCard({
    super.key,
    required this.evento,
    this.categoriaNombre, // <-- Opcional por si el evento no tiene categoría
    required this.onTap,
    required this.onToggleComplete,
  });

  // Convierte Hex (#8C9EFF) a Color
  Color _obtenerColor(String? hexColor) {
    if (hexColor == null || !hexColor.startsWith('#')) {
      return const Color(0xFF8C9EFF);
    }
    return Color(int.parse(hexColor.replaceFirst('#', '0xFF')));
  }

  // Formatea fechas: 12/5/2026 - 15/05/2026
  String _formatearFechaRango(DateTime? inicio, DateTime? fin) {
    if (inicio == null) return '--/--/----';
    String inicioStr = "${inicio.day}/${inicio.month}/${inicio.year}";
    if (fin == null) return inicioStr;
    String finStr = "${fin.day}/${fin.month}/${fin.year}";
    return "$inicioStr - $finStr";
  }

  // Formatea horas: 10:00 am - 08:56 pm
  String _formatearHora12(DateTime? dt) {
    if (dt == null) return '--:--';
    final hora = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final amPm = dt.hour >= 12 ? 'pm' : 'am';
    final minutos = dt.minute.toString().padLeft(2, '0');
    final horaStr = hora.toString().padLeft(2, '0');
    return '$horaStr:$minutos $amPm';
  }

  @override
  Widget build(BuildContext context) {
    final bool completado = evento.isComplete ?? false;
    final bool prioritario = evento.esPrioritario ?? false;
    final Color colorBorde = _obtenerColor(evento.color);

    final colorTextoPrincipal = Theme.of(context).colorScheme.onSurface;
    final colorTextoSecundario = Theme.of(context).colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: onTap,
        child: Opacity(
          opacity: completado ? 0.6 : 1.0,
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.5),
              borderRadius: BorderRadius.circular(16),
              border: prioritario
                  ? Border.all(color: Colors.amber.withOpacity(0.8), width: 1.5)
                  : Border.all(color: Colors.transparent, width: 1.5),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Barra lateral de color del evento
                    Container(width: 6, color: colorBorde),

                    // Checkbox para marcar / desmarcar
                    Padding(
                      padding: const EdgeInsets.only(left: 8.0),
                      child: Center(
                        child: Checkbox(
                          value: completado,
                          activeColor: Colors.blueAccent,
                          onChanged: onToggleComplete,
                        ),
                      ),
                    ),

                    // Contenido textual del evento
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Fila de Título e Icono de Prioridad
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    evento.tittle ?? 'Sin título',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: completado ? Colors.grey : colorTextoPrincipal,
                                      decoration: completado ? TextDecoration.lineThrough : null,
                                    ),
                                  ),
                                ),
                                if (prioritario && !completado)
                                  const Icon(
                                    Icons.star,
                                    color: Colors.amber,
                                    size: 20,
                                  ),
                              ],
                            ),

                            // Descripción
                            if (evento.description != null && evento.description!.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                evento.description!,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: completado ? Colors.grey : colorTextoSecundario,
                                ),
                              ),
                            ],

                            const Divider(height: 16, thickness: 0.5),

                            // --- NUEVO: CATEGORÍA ANTES DE FECHA Y HORA ---
                            if (categoriaNombre != null && categoriaNombre!.isNotEmpty) ...[
                              Row(
                                children: [
                                  const Icon(
                                    Icons.folder_open_outlined,
                                    size: 13,
                                    color: Colors.grey,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    categoriaNombre!,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: completado ? Colors.grey : Colors.blueGrey,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6), // Separación corta antes de las fechas
                            ],

                            // Fila de Fechas y Horas
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.calendar_today,
                                      size: 12,
                                      color: Colors.grey,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      _formatearFechaRango(
                                        evento.fechaInicio,
                                        evento.fechaFin,
                                      ),
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.access_time,
                                      size: 12,
                                      color: Colors.grey,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      "${_formatearHora12(evento.fechaInicio)} - ${_formatearHora12(evento.fechaFin)}",
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}