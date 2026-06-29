import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final fb.FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  AuthRepositoryImpl({fb.FirebaseAuth? auth, FirebaseFirestore? firestore})
      : _auth = auth ?? fb.FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection(AppConstants.usersCollection);

  Future<AppUser> _hydrate(fb.User user) async {
    final doc = await _users.doc(user.uid).get();
    final data = doc.data();
    return AppUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: data?['displayName'] ?? user.displayName ?? 'Player',
      role: data?['role'] ?? AppConstants.rolePlayer,
      linkedPlayerId: data?['linkedPlayerId'],
    );
  }

  @override
  Stream<AppUser?> authStateChanges() {
    return _auth.authStateChanges().asyncMap((user) async {
      if (user == null) return null;
      return _hydrate(user);
    });
  }

  @override
  Future<AppUser> signIn({required String email, required String password}) async {
    final cred = await _auth.signInWithEmailAndPassword(email: email, password: password);
    return _hydrate(cred.user!);
  }

  /// Used once, by whoever sets the app up, to create the single Admin
  /// account. After that, the Admin adds players from inside the app -
  /// regular players don't need their own login if you'd rather keep it
  /// simple (see README "Single Admin Mode" note).
  @override
  Future<AppUser> registerAdmin({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    await _users.doc(cred.user!.uid).set({
      'email': email,
      'displayName': displayName,
      'role': AppConstants.roleAdmin,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return _hydrate(cred.user!);
  }

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  Future<AppUser?> currentUser() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    return _hydrate(user);
  }
}
