class Review {
  final String? id;
  final String targetId;
  final String? userId;
  final String userName;
  final double rating;
  final String comment;
  final String dateAdded;

  Review({
    this.id,
    required this.targetId,
    this.userId,
    required this.userName,
    required this.rating,
    required this.comment,
    String? dateAdded,
  }) : dateAdded = dateAdded ?? DateTime.now().toIso8601String();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'targetId': targetId,
      'userId': userId,
      'userName': userName,
      'rating': rating,
      'comment': comment,
      'dateAdded': dateAdded,
    };
  }

  factory Review.fromMap(Map<String, dynamic> map) {
    return Review(
      id: map['id'] as String?,
      targetId: map['targetId'] as String,
      userId: map['userId'] as String?,
      userName: map['userName'] as String,
      rating: (map['rating'] as num).toDouble(),
      comment: map['comment'] as String,
      dateAdded: map['dateAdded'] as String?,
    );
  }
}
