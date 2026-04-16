import 'package:flutter/material.dart';
import 'package:anotate/models/Events.dart';
// Asegúrate de importar la pantalla donde se agregan los eventos
import 'package:anotate/screens/add_evento_screen.dart'; 

class ProgresoScreen extends StatefulWidget {
  final Map<DateTime, List<Event>> eventos;
  final Function(DateTime dia, int indice, bool completado) onCambiarEstadoEvento;
  final Function(DateTime dia, Event evento) onAgregarEvento;
  final Function(DateTime dia, int indice, Event eventoEditado) onEditarEvento;
  final Function(DateTime dia, int indice) onEliminarEvento;
  final DateTime diaSeleccionado;

  const ProgresoScreen({
    super.key,
    required this.eventos,
    required this.onAgregarEvento,
    required this.onEditarEvento,
    required this.onCambiarEstadoEvento,
    required this.onEliminarEvento,
    required this.diaSeleccionado,
  });

  @override
  State<ProgresoScreen> createState() => _ProgresoScreenState();
}

class _ProgresoScreenState extends State<ProgresoScreen> {
  
  List<Event> _obtenerEventosDelDia() {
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
    if (progreso >= 0.4) return Colors.orange;
    return Colors.red;
  }

  // --- NUEVO MÉTODO PARA NAVEGAR ---
  void _navegarAAddEvento() async {
    final resultado = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddEventoScreen(),
      ),
    );

    if (resultado is Event) {
      widget.onAgregarEvento(widget.diaSeleccionado, resultado);
    }

    // Refrescamos la pantalla al volver para ver el nuevo evento
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final eventos = _obtenerEventosDelDia();
    final total = eventos.length;
    final completados = eventos.where((e) => e.isComplete == true).length;
    final progreso = total == 0 ? 0.0 : completados / total;

    return Scaffold(
      appBar: AppBar(title: const Text("Progreso")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildProgressCard(progreso),
            const SizedBox(height: 20),
            Expanded(
              child: eventos.isEmpty
                  ? const Center(child: Text("No hay eventos"))
                  : ListView.builder(
                      itemCount: eventos.length,
                      itemBuilder: (context, index) => _buildEventoItem(eventos[index], index),
                    ),
            ),
          ],
        ),
      ),
      // --- BOTÓN AÑADIDO AQUÍ ---
      floatingActionButton: FloatingActionButton(
        onPressed: _navegarAAddEvento,
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildProgressCard(double progreso) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text("Progreso del día", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 15),
            LinearProgressIndicator(
              value: progreso,
              color: _colorProgreso(progreso),
              backgroundColor: Colors.grey[200],
              minHeight: 12,
              borderRadius: BorderRadius.circular(10),
            ),
            const SizedBox(height: 8),
            Text("${(progreso * 100).toInt()}% completado"),
          ],
        ),
      ),
    );
  }

  Widget _buildEventoItem(Event evento, int index) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: Checkbox(
          value: evento.isComplete ?? false,
          onChanged: (val) {
            widget.onCambiarEstadoEvento(widget.diaSeleccionado, index, val ?? false);
            setState(() {});
          },
        ),
        title: Text(
          evento.tittle ?? "Sin título",
          style: TextStyle(
            decoration: evento.isComplete == true ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Text(evento.description ?? ""),
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: () {
            widget.onEliminarEvento(widget.diaSeleccionado, index);
            setState(() {});
          },
        ),
      ),
    );
  }
}