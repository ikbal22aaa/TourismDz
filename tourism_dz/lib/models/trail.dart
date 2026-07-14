class Trail {
  final String? id;
  final String name;
  final String description;
  final double startLat;
  final double startLng;
  final double endLat;
  final double endLng;
  final List<Map<String, double>> waypoints;
  final String difficulty;
  final double duration;
  final double distance;
  final String wilaya;
  final String? imageUrl;

  Trail({
    this.id,
    required this.name,
    required this.description,
    required this.startLat,
    required this.startLng,
    required this.endLat,
    required this.endLng,
    List<Map<String, double>>? waypoints,
    this.difficulty = 'Moyen',
    this.duration = 0,
    this.distance = 0,
    required this.wilaya,
    this.imageUrl,
  }) : waypoints = waypoints ?? [];

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'startLat': startLat,
      'startLng': startLng,
      'endLat': endLat,
      'endLng': endLng,
      'waypoints': waypoints,
      'difficulty': difficulty,
      'duration': duration,
      'distance': distance,
      'wilaya': wilaya,
      'imageUrl': imageUrl,
    };
  }

  factory Trail.fromMap(Map<String, dynamic> map) {
    return Trail(
      id: map['id'] as String?,
      name: map['name'] as String,
      description: map['description'] as String,
      startLat: (map['startLat'] as num).toDouble(),
      startLng: (map['startLng'] as num).toDouble(),
      endLat: (map['endLat'] as num).toDouble(),
      endLng: (map['endLng'] as num).toDouble(),
      waypoints: (map['waypoints'] as List<dynamic>?)
              ?.map((w) => Map<String, double>.from(w as Map))
              .toList() ??
          [],
      difficulty: map['difficulty'] as String? ?? 'Moyen',
      duration: (map['duration'] as num?)?.toDouble() ?? 0,
      distance: (map['distance'] as num?)?.toDouble() ?? 0,
      wilaya: map['wilaya'] as String,
      imageUrl: map['imageUrl'] as String?,
    );
  }
}
