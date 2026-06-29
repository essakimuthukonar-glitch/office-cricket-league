import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/player.dart';

/// This is the ONLY file in the players feature that knows what a
/// Firestore document looks like. Everything else talks in terms of the
/// plain `Player` entity.
class PlayerModel extends Player {
  const PlayerModel({
    required super.id,
    required super.name,
    required super.nickname,
    required super.jerseyNumber,
    required super.role,
    required super.battingStyle,
    required super.bowlingStyle,
    super.photoUrl,
    super.isActive,
    super.birthday,
    super.mobileNumber,
    super.notes,
    super.matchesPlayed,
    required super.createdAt,
  });

  factory PlayerModel.fromEntity(Player p) => PlayerModel(
        id: p.id,
        name: p.name,
        nickname: p.nickname,
        jerseyNumber: p.jerseyNumber,
        role: p.role,
        battingStyle: p.battingStyle,
        bowlingStyle: p.bowlingStyle,
        photoUrl: p.photoUrl,
        isActive: p.isActive,
        birthday: p.birthday,
        mobileNumber: p.mobileNumber,
        notes: p.notes,
        matchesPlayed: p.matchesPlayed,
        createdAt: p.createdAt,
      );

  factory PlayerModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return PlayerModel(
      id: doc.id,
      name: data['name'] ?? '',
      nickname: data['nickname'] ?? '',
      jerseyNumber: data['jerseyNumber'] ?? 0,
      role: data['role'] ?? 'Batter',
      battingStyle: data['battingStyle'] ?? 'Right Handed',
      bowlingStyle: data['bowlingStyle'] ?? 'Does Not Bowl',
      photoUrl: data['photoUrl'],
      isActive: data['isActive'] ?? true,
      birthday: (data['birthday'] as Timestamp?)?.toDate(),
      mobileNumber: data['mobileNumber'],
      notes: data['notes'],
      matchesPlayed: data['matchesPlayed'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'name': name,
        'nickname': nickname,
        'jerseyNumber': jerseyNumber,
        'role': role,
        'battingStyle': battingStyle,
        'bowlingStyle': bowlingStyle,
        'photoUrl': photoUrl,
        'isActive': isActive,
        'birthday': birthday != null ? Timestamp.fromDate(birthday!) : null,
        'mobileNumber': mobileNumber,
        'notes': notes,
        'matchesPlayed': matchesPlayed,
        'createdAt': Timestamp.fromDate(createdAt),
        'nameLower': name.toLowerCase(), // enables case-insensitive search (see schema doc)
      };
}
