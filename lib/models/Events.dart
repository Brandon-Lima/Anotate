class Event {
  final int? id;
  final int? userId;
  final String? tittle;
  final String? description;
  final bool? isComplete;
  final DateTime? scheduleAt;
  final DateTime? createdAt;

  Event({
    required this.id,
    required this.userId,
    required this.tittle,
    required this.description,
    required this.isComplete,
    required this.scheduleAt,
    required this.createdAt,
  });

  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      id: json['id'],
      userId: json['user_id'],
      tittle: json['tittle'],
      description: json['description'],
      isComplete: json['is_complete'],
      scheduleAt: DateTime.parse(json['schedule_at']),
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "user_id": userId,
      "tittle": tittle,
      "description": description,
      "is_complete": isComplete,
      "schedule_at": scheduleAt,
    };
  }
}