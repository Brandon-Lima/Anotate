class Evento {
  final String nombre;
  final String descripcion;
  final String tipo;
  bool completado;

  Evento({
    required this.nombre,
    required this.descripcion,
    required this.tipo,
    this.completado = false,
  });

  Map<String, dynamic> aMapa() {
    return {
      'nombre': nombre,
      'descripcion': descripcion,
      'tipo': tipo,
      'completado': completado,
    };
  }

  factory Evento.desdeMapa(Map<String, dynamic> mapa) {
    return Evento(
      nombre: mapa['nombre'] ?? '',
      descripcion: mapa['descripcion'] ?? '',
      tipo: mapa['tipo'] ?? 'Otros',
      completado: mapa['completado'] ?? false,
    );
  }
}