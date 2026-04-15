import 'package:flutter/material.dart';
import 'package:anotate/models/eventos.dart';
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

  final Map<DateTime, List<Evento>> _eventos = {
    DateTime.utc(2026, 3, 23): [
      Evento(
        nombre: 'Examen de Redes',
        descripcion: 'Evaluación parcial',
        tipo: 'Escuela',
      ),
      Evento(
        nombre: 'Reunión de proyecto',
        descripcion: 'Revisión de avances',
        tipo: 'Trabajo',
      ),
      Evento(
        nombre: 'Ir al gimnasio',
        descripcion: 'Rutina de piernas',
        tipo: 'Hogar',
      ),
    ],

    DateTime.utc(2026, 3, 24): [
      Evento(
        nombre: 'Entrega de práctica Flutter',
        descripcion: 'Subir proyecto final',
        tipo: 'Escuela',
      ),
      Evento(
        nombre: 'Cocinar cena',
        descripcion: 'Preparar pasta',
        tipo: 'Cocina',
      ),
    ],

    DateTime.utc(2026, 3, 25): [
      Evento(
        nombre: 'Presentación académica',
        descripcion: 'Exposición en clase',
        tipo: 'Escuela',
      ),
      Evento(
        nombre: 'Jugar FIFA',
        descripcion: 'Partida con amigos',
        tipo: 'Juego',
      ),
      Evento(
        nombre: 'Comprar víveres',
        descripcion: 'Supermercado',
        tipo: 'Hogar',
      ),
      Evento(
        nombre: 'Revisión de código',
        descripcion: 'Optimizar funciones',
        tipo: 'Trabajo',
      ),
      Evento(
        nombre: 'Preparar la cena',
        descripcion: 'Comprar ingredientes y cocinar antes de las 9:00 PM',
        tipo: 'Cocina',
      ),
    ],

    DateTime.utc(2026, 3, 26): [
      Evento(nombre: 'Leer libro', descripcion: 'Capítulo 5', tipo: 'Otros'),
      Evento(
        nombre: 'Salir a correr',
        descripcion: '30 minutos',
        tipo: 'Hogar',
      ),
    ],

    DateTime.utc(2026, 3, 27): [
      Evento(
        nombre: 'Reunión con cliente',
        descripcion: 'Presentar propuesta',
        tipo: 'Trabajo',
      ),
      Evento(
        nombre: 'Ver película',
        descripcion: 'Noche de cine',
        tipo: 'Juego',
      ),
    ],
  };

  void _agregarEvento(DateTime dia, Evento evento) {
    final diaNormalizado = DateTime.utc(dia.year, dia.month, dia.day);

    setState(() {
      if (_eventos[diaNormalizado] == null) {
        _eventos[diaNormalizado] = [];
      }
      _eventos[diaNormalizado]!.add(evento);
    });
  }

  void _editarEvento(DateTime dia, int indice, Evento eventoEditado) {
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
      listaEventos[indice].completado = completado;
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
        eventos: _eventos,
        onAgregarEvento: _agregarEvento,
        onEditarEvento: _editarEvento,
        onEliminarEvento: _eliminarEvento,
        diaSeleccionado: _diaSeleccionadoGlobal,
        onCambiarDiaSeleccionado: _cambiarDiaSeleccionado,
      ),
      ProgresoScreen(
        eventos: _eventos,
        onCambiarEstadoEvento: _cambiarEstadoEvento,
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
