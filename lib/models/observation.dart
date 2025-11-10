class Observation {
  final int? id;
  final int hikeId;
  final String content;
  final String time;
  final String? note;

  Observation({
    this.id,
    required this.hikeId,
    required this.content,
    required this.time,
    this.note,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'hike_id': hikeId,
      'content': content,
      'time': time,
      'note': note,
    };
  }

  factory Observation.fromMap(Map<String, dynamic> map) {
    return Observation(
      id: map['id'],
      hikeId: map['hike_id'],
      content: map['content'],
      time: map['time'],
      note: map['note'],
    );
  }
}
