class Event {
  final int? id;
  final String? userId; 
  final int? categoriaId; 
  final String? tittle; 
  final String? description;
  final bool? isComplete;
  final DateTime? fechaInicio;
  final DateTime? fechaFin;
  final List<dynamic>? repetir; 
  final String? recordatorio; 
  final String? color;
  final bool? esPrioritario;
  final DateTime? createdAt;
  final DateTime? updateAt;

  Event({
    this.id,
    this.userId,
    this.categoriaId,
    this.tittle,
    this.description,
    this.isComplete,
    this.fechaInicio,
    this.fechaFin,
    this.repetir,
    this.recordatorio,
    this.color,
    this.esPrioritario,
    this.createdAt,
    this.updateAt,
  });

  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      id: json['id'],
      userId: json['usuario_id'],
      categoriaId: json['categoria_id'],
      tittle: json['titulo'], 
      description: json['descripcion'], 
      isComplete: json['completado'] ?? false, 
      esPrioritario: json['es_prioritario'] ?? false,
      color: json['color'] ?? '#8C9EFF',
      recordatorio: json['recordatorio'] ?? 'ninguno',
      repetir: json['repetir'],
      // 👇 LECTURA: Convertimos la hora de Supabase a tu hora local (El Salvador)
      fechaInicio: json['fecha_inicio'] != null
          ? DateTime.parse(json['fecha_inicio']).toLocal()
          : null,
      fechaFin: json['fecha_fin'] != null
          ? DateTime.parse(json['fecha_fin']).toLocal()
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at']).toLocal()
          : null,
      updateAt: json['update_at'] != null
          ? DateTime.parse(json['update_at']).toLocal()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) "id": id,
      if (userId != null) "usuario_id": userId, 
      "categoria_id": categoriaId,
      "titulo": tittle, 
      "descripcion": description, 
      "completado": isComplete, 
      "es_prioritario": esPrioritario,
      "color": color,
      "recordatorio": recordatorio,
      "repetir": repetir,
      "fecha_inicio": fechaInicio?.toUtc().toIso8601String(),
      "fecha_fin": fechaFin?.toUtc().toIso8601String(),
      if (updateAt != null) "update_at": updateAt?.toUtc().toIso8601String(),
    };
  }

  Map<String, dynamic> toMap() => toJson();
}