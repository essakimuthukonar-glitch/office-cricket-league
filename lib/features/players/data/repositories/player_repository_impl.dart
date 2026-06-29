import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/player.dart';
import '../../domain/repositories/player_repository.dart';
import '../models/player_model.dart';

class PlayerRepositoryImpl implements PlayerRepository {
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  PlayerRepositoryImpl({FirebaseFirestore? firestore, FirebaseStorage? storage})
      : _firestore = firestore ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance;

  CollectionReference<Map<String, dynamic>> get _col =>
      _firestore.collection(AppConstants.playersCollection);

  @override
  Stream<List<Player>> watchAllPlayers() {
    // Sorted by jersey number by default; UI layer (Module 1 player list)
    // re-sorts client-side for name/role sort options - cheap with <=20 docs.
    return _col.orderBy('jerseyNumber').snapshots().map(
          (snap) => snap.docs.map((d) => PlayerModel.fromFirestore(d)).toList(),
        );
  }

  @override
  Future<Player?> getPlayer(String id) async {
    final doc = await _col.doc(id).get();
    if (!doc.exists) return null;
    return PlayerModel.fromFirestore(doc);
  }

  @override
  Future<void> addPlayer(Player player) async {
    final model = PlayerModel.fromEntity(player);
    await _col.doc(player.id).set(model.toFirestore());
  }

  @override
  Future<void> updatePlayer(Player player) async {
    final model = PlayerModel.fromEntity(player);
    await _col.doc(player.id).update(model.toFirestore());
  }

  @override
  Future<void> deletePlayer(String id) async {
    await _col.doc(id).delete();
    // Note: this does NOT delete the player's historical match/ball records
    // by design - career stats and old scorecards should survive a roster
    // change. See firestore_schema.md "Soft references" note.
  }

  @override
  Future<String> uploadPhoto(String playerId, String localFilePath) async {
    final ref = _storage.ref().child('${AppConstants.playerPhotosPath}/$playerId.jpg');
    await ref.putFile(File(localFilePath));
    return ref.getDownloadURL();
  }
}
