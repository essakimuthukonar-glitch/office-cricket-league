import 'package:equatable/equatable.dart';

/// Domain entity - has ZERO knowledge of Firebase. This is what the rest of
/// the app (UI, providers) talks to. Only auth_repository_impl.dart knows
/// about FirebaseAuth/Firestore.
class AppUser extends Equatable {
  final String uid;
  final String email;
  final String displayName;
  final String role; // AppConstants.roleAdmin or AppConstants.rolePlayer
  final String? linkedPlayerId; // links a login to a Player document, if any

  const AppUser({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.role,
    this.linkedPlayerId,
  });

  bool get isAdmin => role == 'admin';

  @override
  List<Object?> get props => [uid, email, displayName, role, linkedPlayerId];
}
