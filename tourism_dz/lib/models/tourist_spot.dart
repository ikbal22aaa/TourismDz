class TouristSpot {
  final String? id;
  final String name;
  final String description;
  final String category;
  final String wilaya;
  final String? commune;
  final double latitude;
  final double longitude;
  final List<String> imageUrls;
  final double rating;
  final int ratingCount;
  final String? addedBy;
  final String dateAdded;

  TouristSpot({
    this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.wilaya,
    this.commune,
    required this.latitude,
    required this.longitude,
    List<String>? imageUrls,
    this.rating = 0,
    this.ratingCount = 0,
    this.addedBy,
    String? dateAdded,
  })  : imageUrls = imageUrls ?? [],
        dateAdded = dateAdded ?? DateTime.now().toIso8601String();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category,
      'wilaya': wilaya,
      'commune': commune,
      'latitude': latitude,
      'longitude': longitude,
      'imageUrls': imageUrls,
      'rating': rating,
      'ratingCount': ratingCount,
      'addedBy': addedBy,
      'dateAdded': dateAdded,
    };
  }

  factory TouristSpot.fromMap(Map<String, dynamic> map) {
    return TouristSpot(
      id: map['id'] as String?,
      name: map['name'] as String,
      description: map['description'] as String,
      category: map['category'] as String,
      wilaya: map['wilaya'] as String,
      commune: map['commune'] as String?,
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      imageUrls: (map['imageUrls'] as List<dynamic>?)?.cast<String>() ?? [],
      rating: (map['rating'] as num?)?.toDouble() ?? 0,
      ratingCount: (map['ratingCount'] as int?) ?? 0,
      addedBy: map['addedBy'] as String?,
      dateAdded: map['dateAdded'] as String?,
    );
  }
}
