import 'package:flutter/material.dart';
import 'package:anotate/models/Events.dart';
import 'package:anotate/screens/calendario_screen.dart';
import 'package:anotate/screens/progreso_screen.dart';
import 'package:anotate/screens/usuario_screen.dart';
import 'package:anotate/screens/ajustes_screen.dart';

class HomeScreen extends StatefulWidget {
  final Function(ThemeMode) onThemeChanged;

  const HomeScreen({super.key, required this.onThemeChanged});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int index = 0;

  DateTime _diaSeleccionadoGlobal = DateTime.now();

  final Map<DateTime, List<Event>> _eventos = {};

  void _agregarEvento(DateTime dia, Event evento) {
    final diaNormalizado = DateTime.utc(dia.year, dia.month, dia.day);

    setState(() {
      if (_eventos[diaNormalizado] == null) {
        _eventos[diaNormalizado] = [];
      }
      _eventos[diaNormalizado]!.add(evento);
    });
  }

  void _editarEvento(DateTime dia, int indice, Event eventoEditado) {
    final diaNormalizado = DateTime.utc(dia.year, dia.month, dia.day);
    final listaEventos = _eventos[diaNormalizado];

    if (listaEventos == null || indice < 0 || indice >= listaEventos.length) {
      return;
    }

    setState(() {
      listaEventos[indice] = eventoEditado;
    });
  }

  void _eliminarEvento(DateTime dia, int indice) {
    final diaNormalizado = DateTime.utc(dia.year, dia.month, dia.day);
    final listaEventos = _eventos[diaNormalizado];

    if (listaEventos == null || indice < 0 || indice >= listaEventos.length) {
      return;
    }

    setState(() {
      listaEventos.removeAt(indice);

      if (listaEventos.isEmpty) {
        _eventos.remove(diaNormalizado);
      }
    });
  }

  void _cambiarEstadoEvento(DateTime dia, int indice, bool completado) {
    final diaNormalizado = DateTime.utc(dia.year, dia.month, dia.day);
    final listaEventos = _eventos[diaNormalizado];

    if (listaEventos == null || indice < 0 || indice >= listaEventos.length) {
      return;
    }

    setState(() {
      final eventoActual = listaEventos[indice];

      listaEventos[indice] = Event(
        id: eventoActual.id,
        userId: eventoActual.userId,
        tittle: eventoActual.tittle,
        description: eventoActual.description,
        isComplete: completado,
        scheduleAt: eventoActual.scheduleAt,
        createdAt: eventoActual.createdAt,
      );
    });
  }

  void _cambiarDiaSeleccionado(DateTime dia) {
    setState(() {
      _diaSeleccionadoGlobal = DateTime.utc(dia.year, dia.month, dia.day);
    });
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      CalendarioScreen(
        diaSeleccionado: _diaSeleccionadoGlobal,
        onCambiarDiaSeleccionado: _cambiarDiaSeleccionado,
      ),
      ProgresoScreen(
        eventos: _eventos,
        onCambiarEstadoEvento: _cambiarEstadoEvento,
        onAgregarEvento: _agregarEvento,
        onEditarEvento: _editarEvento,
        onEliminarEvento: _eliminarEvento,
        diaSeleccionado: _diaSeleccionadoGlobal,
      ),
      UsuarioScreen(onThemeChanged: widget.onThemeChanged),
      AjustesScreen(onThemeChanged: widget.onThemeChanged),
    ];

    return Scaffold(
      body: IndexedStack(index: index, children: screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (value) {
          setState(() {
            index = value;
          });
        },
        indicatorColor: Theme.of(
          context,
        ).colorScheme.primary.withValues(alpha: 0.25),
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: "Inicio",
          ),
          NavigationDestination(
            icon: Icon(Icons.check_circle_outline),
            selectedIcon: Icon(Icons.check_circle),
            label: "Progreso",
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: "Usuario",
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: "Ajustes",
          ),
        ],
      ),
    );
  }
}
