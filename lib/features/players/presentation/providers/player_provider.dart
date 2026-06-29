import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/player_repository_impl.dart';
import '../../domain/entities/player.dart';
import '../../domain/repositories/player_repository.dart';

final playerRepositoryProvider = Provider<PlayerRepository>((ref) => PlayerRepositoryImpl());

final playersStreamProvider = StreamProvider<List<Player>>((ref) {
  return ref.watch(playerRepositoryProvider).watchAllPlayers();
});

enum PlayerSort { jersey, name, role, matchesPlayed }

final playerSortProvider = StateProvider<PlayerSort>((ref) => PlayerSort.jersey);
final playerSearchQueryProvider = StateProvider<String>((ref) => '');
final showInactivePlayersProvider = StateProvider<bool>((ref) => true);

/// Derived, filtered + sorted list - this is what the Player Management
/// page actually renders. Recomputes automatically whenever the stream,
/// search box, sort choice, or active-filter toggle changes.
final filteredPlayersProvider = Provider<List<Player>>((ref) {
  final players = ref.watch(playersStreamProvider).value ?? [];
  final query = ref.watch(playerSearchQueryProvider).toLowerCase();
  final sort = ref.watch(playerSortProvider);
  final showInactive = ref.watch(showInactivePlayersProvider);

  var result = players.where((p) {
    if (!showInactive && !p.isActive) return false;
    if (query.isEmpty) return true;
    return p.name.toLowerCase().contains(query) ||
        p.nickname.toLowerCase().contains(query) ||
        p.jerseyNumber.toString() == query;
  }).toList();

  switch (sort) {
    case PlayerSort.jersey:
      result.sort((a, b) => a.jerseyNumber.compareTo(b.jerseyNumber));
      break;
    case PlayerSort.name:
      result.sort((a, b) => a.name.compareTo(b.name));
      break;
    case PlayerSort.role:
      result.sort((a, b) => a.role.compareTo(b.role));
      break;
    case PlayerSort.matchesPlayed:
      result.sort((a, b) => b.matchesPlayed.compareTo(a.matchesPlayed));
      break;
  }
  return result;
});

final playerControllerProvider = Provider<PlayerController>((ref) {
  return PlayerController(ref.watch(playerRepositoryProvider));
});

class PlayerController {
  final PlayerRepository _repo;
  PlayerController(this._repo);

  Future<void> add(Player player) => _repo.addPlayer(player);
  Future<void> update(Player player) => _repo.updatePlayer(player);
  Future<void> delete(String id) => _repo.deletePlayer(id);
  Future<String> uploadPhoto(String id, String path) => _repo.uploadPhoto(id, path);
}
