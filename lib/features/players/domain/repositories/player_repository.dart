import '../entities/player.dart';

abstract class PlayerRepository {
  Stream<List<Player>> watchAllPlayers();
  Future<Player?> getPlayer(String id);
  Future<void> addPlayer(Player player);
  Future<void> updatePlayer(Player player);
  Future<void> deletePlayer(String id);
  Future<String> uploadPhoto(String playerId, String localFilePath);
}
