class Guide {
  final String? id;
  final String nomComplet;
  final String telephone;
  final String? email;
  final String? photoUrl;
  final String wilaya;
  final List<String> languages;
  final List<String> specialties;
  final double rating;
  final int ratingCount;
  final String bio;
  final double pricePerDay;
  final bool available;
  final String? userId;
  final String dateAdded;

  Guide({
    this.id,
    required this.nomComplet,
    required this.telephone,
    this.email,
    this.photoUrl,
    required this.wilaya,
    List<String>? languages,
    List<String>? specialties,
    this.rating = 0,
    this.ratingCount = 0,
    this.bio = '',
    this.pricePerDay = 0,
    this.available = true,
    this.userId,
    String? dateAdded,
  })  : languages = languages ?? ['Français', 'Arabe'],
        specialties = specialties ?? ['Randonnée'],
        dateAdded = dateAdded ?? DateTime.now().toIso8601String();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nomComplet': nomComplet,
      'telephone': telephone,
      'email': email,
      'photoUrl': photoUrl,
      'wilaya': wilaya,
      'languages': languages,
      'specialties': specialties,
      'rating': rating,
      'ratingCount': ratingCount,
      'bio': bio,
      'pricePerDay': pricePerDay,
      'available': available,
      'userId': userId,
      'dateAdded': dateAdded,
    };
  }

  factory Guide.fromMap(Map<String, dynamic> map) {
    return Guide(
      id: map['id'] as String?,
      nomComplet: map['nomComplet'] as String,
      telephone: map['telephone'] as String,
      email: map['email'] as String?,
      photoUrl: map['photoUrl'] as String?,
      wilaya: map['wilaya'] as String,
      languages: (map['languages'] as List<dynamic>?)?.cast<String>() ?? ['Français', 'Arabe'],
      specialties: (map['specialties'] as List<dynamic>?)?.cast<String>() ?? ['Randonnée'],
      rating: (map['rating'] as num?)?.toDouble() ?? 0,
      ratingCount: (map['ratingCount'] as int?) ?? 0,
      bio: map['bio'] as String? ?? '',
      pricePerDay: (map['pricePerDay'] as num?)?.toDouble() ?? 0,
      available: map['available'] as bool? ?? true,
      userId: map['userId'] as String?,
      dateAdded: map['dateAdded'] as String?,
    );
  }
}
