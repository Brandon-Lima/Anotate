import 'package:flutter/material.dart';
import 'package:anotate/models/eventos.dart';

class AddEventoScreen extends StatefulWidget {
  final Evento? eventoInicial;

  const AddEventoScreen({super.key, this.eventoInicial});

  @override
  State<AddEventoScreen> createState() => _AddEventoScreenState();
}

class _AddEventoScreenState extends State<AddEventoScreen> {
  late TextEditingController _controladorNombre;
  late TextEditingController _controladorDescripcion;

  final List<String> _tiposEvento = [
    'Seleccione un tipo',
    'Trabajo',
    'Hogar',
    'Escuela',
    'Juego',
    'Cocina',
    'Otros',
  ];

  String _tipoSeleccionado = 'Seleccione un tipo';

  @override
  void initState() {
    super.initState();

    _controladorNombre = TextEditingController(
      text: widget.eventoInicial?.nombre ?? '',
    );

    _controladorDescripcion = TextEditingController(
      text: widget.eventoInicial?.descripcion ?? '',
    );

    _tipoSeleccionado = widget.eventoInicial?.tipo ?? 'Trabajo';
  }

  @override
  void dispose() {
    _controladorNombre.dispose();
    _controladorDescripcion.dispose();
    super.dispose();
  }

  void _guardarEvento() {
    final nombre = _controladorNombre.text.trim();
    final descripcion = _controladorDescripcion.text.trim();

    if (nombre.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('El nombre del evento es obligatorio')),
      );
      return;
    }

    final nuevoEvento = Evento(
      nombre: nombre,
      descripcion: descripcion,
      tipo: _tipoSeleccionado,
    );

    Navigator.pop(context, nuevoEvento);
  }

  @override
  Widget build(BuildContext context) {
    final bool editando = widget.eventoInicial != null;

    return Scaffold(
      appBar: AppBar(title: Text(editando ? "Editar Evento" : "Nuevo Evento")),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                TextField(
                  controller: _controladorNombre,
                  decoration: InputDecoration(
                    labelText: "Nombre del evento",
                    filled: true,
                    fillColor: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerHighest,

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),

                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                    ),

                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.primary,
                        width: 2,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _controladorDescripcion,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: "Descripción",
                    filled: true,
                    fillColor: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerHighest,

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),

                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                    ),

                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.primary,
                        width: 2,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                DropdownButtonFormField<String>(
                  initialValue: _tipoSeleccionado,
                  dropdownColor: Theme.of(
                    context,
                  ).colorScheme.surfaceContainerHighest,
                  items: _tiposEvento.map((tipo) {
                    return DropdownMenuItem(
                      value: tipo,
                      child: Text(
                        tipo,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: (valor) {
                    if (valor != null) {
                      setState(() {
                        _tipoSeleccionado = valor;
                      });
                    }
                  },
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  decoration: InputDecoration(
                    labelText: "Tipo de evento",
                    filled: true,
                    fillColor: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerHighest,

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),

                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                    ),

                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.primary,
                        width: 2,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _guardarEvento,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Theme.of(context).colorScheme.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(editando ? "Guardar cambios" : "Guardar"),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
