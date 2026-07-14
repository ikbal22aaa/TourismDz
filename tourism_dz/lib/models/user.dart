class User {
  final String? id;
  final String nomComplet;
  final String email;
  final String? telephone;
  final String? photoUrl;
  final String dateInscription;
  final String preferredLanguage;
  final String role;

  User({
    this.id,
    required this.nomComplet,
    required this.email,
    this.telephone,
    this.photoUrl,
    String? dateInscription,
    this.preferredLanguage = 'fr',
    this.role = 'user',
  }) : dateInscription = dateInscription ?? DateTime.now().toIso8601String();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nomComplet': nomComplet,
      'email': email,
      'telephone': telephone,
      'photoUrl': photoUrl,
      'dateInscription': dateInscription,
      'preferredLanguage': preferredLanguage,
      'role': role,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] as String?,
      nomComplet: map['nomComplet'] as String,
      email: map['email'] as String,
      telephone: map['telephone'] as String?,
      photoUrl: map['photoUrl'] as String?,
      dateInscription: map['dateInscription'] as String?,
      preferredLanguage: map['preferredLanguage'] as String? ?? 'fr',
      role: map['role'] as String? ?? 'user',
    );
  }
}
