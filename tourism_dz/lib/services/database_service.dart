import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/tourist_spot.dart';
import '../models/guide.dart';
import '../models/review.dart';
import '../models/trail.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  DatabaseService._init();

  Map<String, dynamic> _docData(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    data['id'] = doc.id;
    return data;
  }

  // ─── TOURIST SPOTS ─────────────────────────────────────────

  Future<List<TouristSpot>> getSpots({
    String? category,
    String? wilaya,
    String? search,
  }) async {
    Query<Map<String, dynamic>> query = _firestore.collection('spots').orderBy('dateAdded', descending: true);

    if (category != null && category.isNotEmpty) {
      query = query.where('category', isEqualTo: category);
    }
    if (wilaya != null && wilaya.isNotEmpty) {
      query = query.where('wilaya', isEqualTo: wilaya);
    }

    final snapshot = await query.get();
    final spots = snapshot.docs.map((doc) => TouristSpot.fromMap(_docData(doc))).toList();

    if (search != null && search.isNotEmpty) {
      final q = search.toLowerCase();
      return spots.where((s) =>
          s.name.toLowerCase().contains(q) ||
          s.description.toLowerCase().contains(q)).toList();
    }

    return spots;
  }

  Future<TouristSpot?> getSpotById(String id) async {
    final doc = await _firestore.collection('spots').doc(id).get();
    if (doc.exists) {
      final data = doc.data()!;
      data['id'] = id;
      return TouristSpot.fromMap(data);
    }
    return null;
  }

  Future<String> addSpot(TouristSpot spot) async {
    final doc = await _firestore.collection('spots').add(spot.toMap()..remove('id'));
    return doc.id;
  }

  Future<List<TouristSpot>> getSpotsByUser(String userId) async {
    final snapshot = await _firestore
        .collection('spots')
        .where('addedBy', isEqualTo: userId)
        .orderBy('dateAdded', descending: true)
        .get();
    return snapshot.docs.map((doc) => TouristSpot.fromMap(_docData(doc))).toList();
  }

  Future<int> getSpotsCount() async {
    final snapshot = await _firestore.collection('spots').get();
    return snapshot.docs.length;
  }

  // ─── GUIDES ────────────────────────────────────────────────

  Future<List<Guide>> getGuides({String? wilaya, String? search}) async {
    Query<Map<String, dynamic>> query = _firestore.collection('guides').where('available', isEqualTo: true);

    if (wilaya != null && wilaya.isNotEmpty) {
      query = query.where('wilaya', isEqualTo: wilaya);
    }

    final snapshot = await query.get();
    final guides = snapshot.docs.map((doc) => Guide.fromMap(_docData(doc))).toList();

    if (search != null && search.isNotEmpty) {
      final q = search.toLowerCase();
      return guides.where((g) =>
          g.nomComplet.toLowerCase().contains(q)).toList();
    }

    return guides;
  }

  Future<Guide?> getGuideById(String id) async {
    final doc = await _firestore.collection('guides').doc(id).get();
    if (doc.exists) {
      final data = doc.data()!;
      data['id'] = id;
      return Guide.fromMap(data);
    }
    return null;
  }

  Future<String> addGuide(Guide guide) async {
    final doc = await _firestore.collection('guides').add(guide.toMap()..remove('id'));
    return doc.id;
  }

  Future<int> getGuidesCount() async {
    final snapshot = await _firestore.collection('guides').get();
    return snapshot.docs.length;
  }

  // ─── REVIEWS ───────────────────────────────────────────────

  Future<List<Review>> getReviews(String targetId) async {
    final snapshot = await _firestore
        .collection('reviews')
        .where('targetId', isEqualTo: targetId)
        .orderBy('dateAdded', descending: true)
        .get();
    return snapshot.docs.map((doc) => Review.fromMap(_docData(doc))).toList();
  }

  Future<String> addReview(Review review) async {
    final doc = await _firestore.collection('reviews').add(review.toMap()..remove('id'));

    final reviews = await getReviews(review.targetId);
    double avgRating = 0;
    if (reviews.isNotEmpty) {
      avgRating = reviews.map((r) => r.rating).reduce((a, b) => a + b) / reviews.length;
    }

    if (review.userId == null) {
      await _firestore.collection('spots').doc(review.targetId).update({
        'rating': avgRating,
        'ratingCount': reviews.length,
      });
    }

    return doc.id;
  }

  // ─── TRAILS ────────────────────────────────────────────────

  Future<List<Trail>> getTrails({String? wilaya, String? difficulty}) async {
    Query<Map<String, dynamic>> query = _firestore.collection('trails');

    if (wilaya != null && wilaya.isNotEmpty) {
      query = query.where('wilaya', isEqualTo: wilaya);
    }
    if (difficulty != null && difficulty.isNotEmpty) {
      query = query.where('difficulty', isEqualTo: difficulty);
    }

    final snapshot = await query.get();
    return snapshot.docs.map((doc) => Trail.fromMap(_docData(doc))).toList();
  }

  Future<List<Trail>> getTrailsForOffline() async {
    final snapshot = await _firestore.collection('trails').get();
    return snapshot.docs.map((doc) => Trail.fromMap(_docData(doc))).toList();
  }
}
