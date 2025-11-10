class Hike {
  final int? id;
  final String name;
  final String location;
  final String date; // lưu dạng string cho đơn giản
  final bool hasParking;
  final double lengthKm;
  final String difficulty;
  final String? description;
  final String? weather;
  final int? groupSize;

  Hike({
    this.id,
    required this.name,
    required this.location,
    required this.date,
    required this.hasParking,
    required this.lengthKm,
    required this.difficulty,
    this.description,
    this.weather,
    this.groupSize,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'location': location,
      'date': date,
      'has_parking': hasParking ? 1 : 0,
      'length_km': lengthKm,
      'difficulty': difficulty,
      'description': description,
      'weather': weather,
      'group_size': groupSize,
    };
  }

  factory Hike.fromMap(Map<String, dynamic> map) {
    return Hike(
      id: map['id'],
      name: map['name'],
      location: map['location'],
      date: map['date'],
      hasParking: map['has_parking'] == 1,
      lengthKm: (map['length_km'] as num).toDouble(),
      difficulty: map['difficulty'],
      description: map['description'],
      weather: map['weather'],
      groupSize: map['group_size'],
    );
  }
}
