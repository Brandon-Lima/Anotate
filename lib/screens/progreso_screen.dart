import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:anotate/screens/agregar_evento_screen.dart';
import 'package:anotate/screens/editar_evento_screen.dart';
import 'package:anotate/models/evento_modelo.dart'; 
import 'package:anotate/widgets/evento_card.dart';
import 'package:anotate/widgets/barra_progresion.dart';

class ProgresoScreen extends StatefulWidget {
  final DateTime? fechaSeleccionada;

  const ProgresoScreen({super.key, this.fechaSeleccionada});

  @override
  State<ProgresoScreen> createState() => _ProgresoScreenState();
}

class _ProgresoScreenState extends State<ProgresoScreen> {
  final _supabase = Supabase.instance.client;
  late DateTime _fechaVisible;
  bool _isLoading = false;

  // Lista para guardar el JSON original y extraer la categoría
  List<Map<String, dynamic>> _eventosRawData = [];
  List<Event> _eventos = [];

  @override
  void initState() {
    super.initState();
    _fechaVisible = widget.fechaSeleccionada ?? DateTime.now();
    _cargarEventosDelDia();
  }

  // ==========================================
  // OPERACIONES DE BASE DE DATOS (CRUD REAL)
  // ==========================================

  Future<void> _cargarEventosDelDia() async {
    setState(() => _isLoading = true);

    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('Usuario no autenticado');

      final inicioDia = DateTime(_fechaVisible.year, _fechaVisible.month, _fechaVisible.day).toIso8601String();
      final finDia = DateTime(_fechaVisible.year, _fechaVisible.month, _fechaVisible.day, 23, 59, 59).toIso8601String();

      final response = await _supabase
          .from('eventos')
          .select('*, categorias(nombre)') 
          .eq('usuario_id', userId)
          .gte('fecha_inicio', inicioDia)
          .lte('fecha_inicio', finDia);

      final listaJSON = List<Map<String, dynamic>>.from(response);
      List<Event> listaTemporal = listaJSON.map((json) => Event.fromJson(json)).toList();

      // --- LOGICA DE ORDENAMIENTO ---
      List<int> indices = List<int>.generate(listaTemporal.length, (i) => i);
      
      indices.sort((i, j) {
        final a = listaTemporal[i];
        final b = listaTemporal[j];

        // 1. Prioridad primero
        final bool priorA = a.esPrioritario ?? false;
        final bool priorB = b.esPrioritario ?? false;
        if (priorA != priorB) return priorA ? -1 : 1;
        
        // 2. Agrupados por id de categoría
        final int catA = a.categoriaId ?? 0;
        final int catB = b.categoriaId ?? 0;
        if (catA != catB) return catA.compareTo(catB);

        // 3. Orden por hora de inicio
        final DateTime horaA = a.fechaInicio ?? DateTime.now();
        final DateTime horaB = b.fechaInicio ?? DateTime.now();
        return horaA.compareTo(horaB);
      });

      if (mounted) {
        setState(() {
          _eventos = indices.map((i) => listaTemporal[i]).toList();
          _eventosRawData = indices.map((i) => listaJSON[i]).toList();
        });
      }
    } catch (e) {
      if (mounted) {
        // SOLUCIÓN: Esperar a que termine de dibujar (build) antes de usar el context
        WidgetsBinding.instance.addPostFrameCallback((_) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error al cargar eventos: $e'), backgroundColor: Colors.red),
          );
        });
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _eliminarEvento(int idEvento) async {
    try {
      await _supabase.from('eventos').delete().eq('id', idEvento);

      final index = _eventos.indexWhere((evento) => evento.id == idEvento);
      if (index != -1) {
        setState(() {
          _eventos.removeAt(index);
          _eventosRawData.removeAt(index);
        });
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Evento eliminado exitosamente'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al eliminar: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _actualizarEstadoEvento(Event evento, bool completado) async {
    if (evento.id == null) return;
    
    try {
      await _supabase
          .from('eventos')
          .update({'completado': completado})
          .eq('id', evento.id!);
          
      await _cargarEventosDelDia();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al actualizar: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  // ==========================================
  // COMPONENTES DE INTERFAZ
  // ==========================================

  void _mostrarOpcionesDeEvento(Event evento) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[600],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.edit_outlined, color: Colors.blueAccent),
                title: const Text('Editar evento'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EditarEventoScreen(evento: evento),
                    ),
                  ).then((_) => _cargarEventosDelDia());
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.redAccent),
                title: const Text(
                  'Eliminar evento',
                  style: TextStyle(color: Colors.redAccent),
                ),
                onTap: () {
                  Navigator.pop(context);
                  if (evento.id != null) {
                    _eliminarEvento(evento.id!);
                  }
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final textoFecha = "${_fechaVisible.day}/${_fechaVisible.month}/${_fechaVisible.year}";

    return Scaffold(
      appBar: AppBar(
        title: Text('Progreso - $textoFecha', style: const TextStyle(fontSize: 20)),
        centerTitle: false,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _eventos.isEmpty
              ? const Center(
                  child: Text(
                    'No hay eventos para este día.',
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      BarraProgresion(eventos: _eventos),
                      
                      const SizedBox(height: 8),
                      
                      Expanded(
                        child: ListView.builder(
                          itemCount: _eventos.length,
                          itemBuilder: (context, index) {
                            final evento = _eventos[index];
                            
                            final rawData = _eventosRawData[index];
                            final String? nombreCat = rawData['categorias'] != null 
                                ? rawData['categorias']['nombre'] as String? 
                                : null;
                            
                            return EventoCard(
                              evento: evento,
                              categoriaNombre: nombreCat, 
                              onTap: () => _mostrarOpcionesDeEvento(evento),
                              onToggleComplete: (bool? valor) {
                                if (valor != null) {
                                  _actualizarEstadoEvento(evento, valor);
                                }
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AgregarEventoScreen(fechaInicial: _fechaVisible),
            ),
          ).then((_) => _cargarEventosDelDia());
        },
        icon: const Icon(Icons.add),
        label: const Text('Añadir evento'),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
    );
  }
}