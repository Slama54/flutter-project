import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import '../models/player.dart';

class FirebaseService {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final FirebaseStorage storage = FirebaseStorage.instance;

  // Fetch all clubs
  Stream<List<Map<String, dynamic>>> fetchClubs() {
    return firestore.collection('clubs').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList());
  }

  // Add a club
  Future<void> addClub(String libelle) async {
    try {
      await firestore.collection('clubs').add({'libelle': libelle});
    } catch (e) {
      print('Error adding club: $e');
    }
  }

  // Update a club
  Future<void> updateClub(String clubId, String newLibelle) async {
    try {
      await firestore.collection('clubs').doc(clubId).update({'libelle': newLibelle});
      print('Club updated successfully: $newLibelle');
    } catch (e) {
      print('Error updating club: $e');
    }
  }

  // Delete a club
  Future<void> deleteClub(String clubId) async {
    try {
      await firestore.collection('clubs').doc(clubId).delete();
      print('Club deleted successfully.');
    } catch (e) {
      print('Error deleting club: $e');
    }
  }

  // Fetch players by club
  Stream<List<Map<String, dynamic>>> fetchPlayers(String clubId) {
    return firestore
        .collection('players')
        .where('clubId', isEqualTo: clubId)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList());
  }

  // Fetch a single club by its ID
  Future<Map<String, dynamic>?> getClubById(String clubId) async {
    try {
      final doc = await firestore.collection('clubs').doc(clubId).get();
      if (doc.exists) {
        return {'id': doc.id, ...doc.data()!};
      } else {
        print('Club not found');
        return null;
      }
    } catch (e) {
      print('Error fetching club: $e');
      return null;
    }
  }

  // Add a player
  Future<void> addPlayer(Map<String, dynamic> data) async {
    try {
      await firestore.collection('players').add(data);
      print("Player added: $data");
    } catch (e) {
      print('Error adding player: $e');
    }
  }

  // Update a player
  Future<void> updatePlayer(String playerId, Map<String, dynamic> data) async {
    try {
      await firestore.collection('players').doc(playerId).update(data);
    } catch (e) {
      print('Error updating player: $e');
    }
  }

  // Delete a player
  Future<void> deletePlayer(String playerId) async {
    try {
      await firestore.collection('players').doc(playerId).delete();
    } catch (e) {
      print('Error deleting player: $e');
    }
  }

  // Fetch players by search query (name, surname, club, or phone number)
  Stream<List<Player>> fetchPlayersByQuery(String query) {
    try {
      if (query.isEmpty) {
        return firestore.collection('players').snapshots().map((snapshot) =>
            snapshot.docs.map((doc) => Player.fromMap(doc.id, doc.data())).toList());
      } else {
        return firestore
            .collection('players')
            .where('nom', isGreaterThanOrEqualTo: query)
            .where('nom', isLessThanOrEqualTo: '$query\uf8ff')
            .snapshots()
            .map((snapshot) =>
            snapshot.docs.map((doc) => Player.fromMap(doc.id, doc.data())).toList());
      }
    } catch (e) {
      print('Error fetching players by query: $e');
      return const Stream.empty();
    }
  }

  // Upload photo
  Future<String> uploadPhoto(File file, String fileName) async {
    try {
      final ref = storage.ref().child('photos/$fileName');
      await ref.putFile(file);
      return await ref.getDownloadURL();
    } catch (e) {
      print("Error uploading photo: $e");
      return "";
    }
  }
}
