class Event {
  final int id;
  final int user_id;
  final String tittle;
  final String description;
  final bool is_complete;
  final DateTime schedule_at;
  final DateTime created_at;

  Event({
    required this.id,
    required this.user_id,
    required this.tittle,
    required this.description,
    required this.is_complete,
    required this.schedule_at,
    required this.created_at,
  });

  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      id: json['id'] as int,
      user_id: json['user_id'] as int,
      tittle: json['tittle'] as String,
      description: json['description'] as String,
      is_complete: json['is_complete'] as bool,
      schedule_at: json['schedule_at'] as DateTime,
      created_at: json['created_at'] as DateTime,
    );
  }



  Map<String , dynamic>toJson(){
    return {
      "id":id, 
      "user_id":user_id,
      "tittle":tittle,
      "description": description,
      "is_complete":is_complete,
      "schedule_at":schedule_at
    };
  }
}
