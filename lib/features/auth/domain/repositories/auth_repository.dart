import '../entities/app_user.dart';

/// Abstract contract. The presentation layer (providers/UI) depends on THIS,
/// never on Firebase directly. Swap the impl (e.g. for testing) without
/// touching any UI code.
abstract class AuthRepository {
  Stream<AppUser?> authStateChanges();

  Future<AppUser> signIn({required String email, required String password});

  Future<AppUser> registerAdmin({
    required String email,
    required String password,
    required String displayName,
  });

  Future<void> signOut();

  Future<AppUser?> currentUser();
}
