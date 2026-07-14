import 'package:firebase_auth/firebase_auth.dart' hide User;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart';

class AuthService {
  static final AuthService instance = AuthService._init();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  AuthService._init();

  User? _currentUser;

  User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  Stream<User?> get authStateChanges {
    return _auth.authStateChanges().asyncMap((firebaseUser) async {
      if (firebaseUser == null) {
        _currentUser = null;
        return null;
      }
      await _loadUserFromFirestore(firebaseUser.uid);
      return _currentUser;
    });
  }

  Future<void> _loadUserFromFirestore(String uid) async {
    final doc = await _firestore.collection('utilisateurs').doc(uid).get();
    if (doc.exists) {
      final data = doc.data()!;
      data['id'] = uid;
      _currentUser = User.fromMap(data);
    }
  }

  Future<User?> login(String email, String password) async {
    try {
      final result = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await _loadUserFromFirestore(result.user!.uid);
      return _currentUser;
    } on FirebaseAuthException {
      return null;
    }
  }

  Future<User?> register({
    required String nomComplet,
    required String email,
    required String password,
    required String telephone,
  }) async {
    try {
      final result = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = result.user!.uid;
      final user = User(
        id: uid,
        nomComplet: nomComplet.trim(),
        email: email.trim(),
        telephone: telephone.trim(),
      );
      await _firestore.collection('utilisateurs').doc(uid).set(user.toMap()..remove('id'));
      _currentUser = user;
      return user;
    } on FirebaseAuthException {
      return null;
    }
  }

  Future<bool> emailExists(String email) async {
    try {
      final methods = await _auth.fetchSignInMethodsForEmail(email.trim());
      return methods.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<User?> getUserById(String id) async {
    final doc = await _firestore.collection('utilisateurs').doc(id).get();
    if (doc.exists) {
      final data = doc.data()!;
      data['id'] = id;
      return User.fromMap(data);
    }
    return null;
  }

  Future<void> logout() async {
    await _auth.signOut();
    _currentUser = null;
  }

  Future<void> updateProfile({String? nomComplet, String? telephone, String? photoUrl}) async {
    if (_currentUser?.id == null) return;
    final data = <String, dynamic>{};
    if (nomComplet != null) data['nomComplet'] = nomComplet;
    if (telephone != null) data['telephone'] = telephone;
    if (photoUrl != null) data['photoUrl'] = photoUrl;
    await _firestore.collection('utilisateurs').doc(_currentUser!.id).update(data);
    await _loadUserFromFirestore(_currentUser!.id!);
  }
}
