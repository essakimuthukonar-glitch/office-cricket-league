import 'package:equatable/equatable.dart';

class Player extends Equatable {
  final String id;
  final String name;
  final String nickname;
  final int jerseyNumber;
  final String role; // Batter / Bowler / All Rounder / Wicket Keeper
  final String battingStyle;
  final String bowlingStyle;
  final String? photoUrl;
  final bool isActive;
  final DateTime? birthday;
  final String? mobileNumber;
  final String? notes;
  final int matchesPlayed;
  final DateTime createdAt;

  const Player({
    required this.id,
    required this.name,
    required this.nickname,
    required this.jerseyNumber,
    required this.role,
    required this.battingStyle,
    required this.bowlingStyle,
    this.photoUrl,
    this.isActive = true,
    this.birthday,
    this.mobileNumber,
    this.notes,
    this.matchesPlayed = 0,
    required this.createdAt,
  });

  Player copyWith({
    String? name,
    String? nickname,
    int? jerseyNumber,
    String? role,
    String? battingStyle,
    String? bowlingStyle,
    String? photoUrl,
    bool? isActive,
    DateTime? birthday,
    String? mobileNumber,
    String? notes,
    int? matchesPlayed,
  }) {
    return Player(
      id: id,
      name: name ?? this.name,
      nickname: nickname ?? this.nickname,
      jerseyNumber: jerseyNumber ?? this.jerseyNumber,
      role: role ?? this.role,
      battingStyle: battingStyle ?? this.battingStyle,
      bowlingStyle: bowlingStyle ?? this.bowlingStyle,
      photoUrl: photoUrl ?? this.photoUrl,
      isActive: isActive ?? this.isActive,
      birthday: birthday ?? this.birthday,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      notes: notes ?? this.notes,
      matchesPlayed: matchesPlayed ?? this.matchesPlayed,
      createdAt: createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id, name, nickname, jerseyNumber, role, battingStyle, bowlingStyle,
        photoUrl, isActive, birthday, mobileNumber, notes, matchesPlayed, createdAt,
      ];
}
