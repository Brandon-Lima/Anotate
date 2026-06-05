import 'package:flutter/material.dart';
import 'package:anotate/models/evento_modelo.dart';

class BarraProgresion extends StatelessWidget {
  final List<Event> eventos;

  const BarraProgresion({super.key, required this.eventos});

  @override
  Widget build(BuildContext context) {
    // 1. Calcular métricas
    final int total = eventos.length;
    final int completados = eventos.where((e) => e.isComplete == true).toList().length;
    final double porcentaje = total == 0 ? 0.0 : completados / total;
    final int porcentajeTexto = (porcentaje * 100).round();

    // 2. Mensaje dinámico según el avance
    String mensaje = '¡Es un gran día!';
    if (porcentaje >= 0.5 && porcentaje < 1.0) mensaje = '¡Vas por buen camino!';
    if (porcentaje == 1.0 && total > 0) mensaje = '¡Día perfecto completado!';

    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.4),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                mensaje,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              Text(
                '$completados/$total ($porcentajeTexto%)',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Barra de progreso estilizada
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: porcentaje,
              minHeight: 12,
              backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation<Color>(
                porcentaje == 1.0 ? Colors.green : Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}