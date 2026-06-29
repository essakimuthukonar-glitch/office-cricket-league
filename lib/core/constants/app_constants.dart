/// Central place for every "magic string" and tunable constant in the app.
/// Keeping these here means Module 2+ (Team Generator, Match Setup, Scoring)
/// all reference the SAME source of truth.
class AppConstants {
  AppConstants._();

  static const String appName = 'Office Cricket League';

  // ---- Firestore collection names ----
  static const String usersCollection = 'users';
  static const String playersCollection = 'players';
  static const String matchesCollection = 'matches';
  static const String teamsSubcollection = 'teams';
  static const String inningsSubcollection = 'innings';
  static const String ballsSubcollection = 'balls';
  static const String careerStatsCollection = 'career_stats';
  static const String seasonsCollection = 'seasons';
  static const String notificationsCollection = 'notifications';

  // ---- Storage paths ----
  static const String playerPhotosPath = 'player_photos';

  // ---- Roles ----
  static const String roleAdmin = 'admin';
  static const String rolePlayer = 'player';

  // ---- Player roles (cricket role, not app role) ----
  static const List<String> playerRoles = [
    'Batter',
    'Bowler',
    'All Rounder',
    'Wicket Keeper',
  ];

  static const List<String> battingStyles = ['Right Handed', 'Left Handed'];

  static const List<String> bowlingStyles = [
    'Right Arm Fast',
    'Right Arm Medium',
    'Right Arm Off Spin',
    'Right Arm Leg Spin',
    'Left Arm Fast',
    'Left Arm Medium',
    'Left Arm Orthodox',
    'Left Arm Chinaman',
    'Does Not Bowl',
  ];

  // ---- Match overs presets ----
  static const List<int> oversPresets = [5, 6, 8, 10, 12, 15, 20];

  // ---- Squad size limits (from your spec: usually 14-20) ----
  static const int minPlayersPerMatch = 12; // 6v6 minimum to feel like a match
  static const int maxSquadSize = 20;

  static const int dotBallDurationMs = 250; // animation tuning, used in Module 3
}
