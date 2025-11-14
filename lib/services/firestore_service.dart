import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/skill.dart';
import '../models/session.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Reference to the 'users' collection
  CollectionReference get _usersRef => _db.collection('users');

  // --- User Methods ---

  /// Creates a new user document in Firestore after sign-up
  Future<void> createUser({
    required String userId,
    required String email,
  }) async {
    try {
      await _usersRef.doc(userId).set({
        'uid': userId,
        'email': email,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to create user document: $e');
    }
  }

  /// Fetches a user's document
  Future<DocumentSnapshot> getUserDoc(String userId) async {
    return await _usersRef.doc(userId).get();
  }

  /// Checks if a user document exists
  Future<bool> userExists(String userId) async {
    final doc = await _usersRef.doc(userId).get();
    return doc.exists;
  }

  // --- Skills Methods ---

  /// Creates a new skill for a user
  Future<void> createSkill({
    required String userId,
    required Skill skill,
  }) async {
    try {
      await _usersRef
          .doc(userId)
          .collection('skills')
          .doc(skill.id)
          .set({
        'id': skill.id,
        'name': skill.name,
        'emoji': skill.emoji,
        'totalHours': skill.totalHours,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to create skill: $e');
    }
  }

  /// Updates a skill's total hours
  Future<void> updateSkillHours({
    required String userId,
    required String skillId,
    required double totalHours,
  }) async {
    try {
      await _usersRef
          .doc(userId)
          .collection('skills')
          .doc(skillId)
          .update({
        'totalHours': totalHours,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update skill hours: $e');
    }
  }

  /// Deletes a skill and all its sessions
  Future<void> deleteSkill({
    required String userId,
    required String skillId,
  }) async {
    try {
      final batch = _db.batch();

      // Delete the skill document
      batch.delete(_usersRef.doc(userId).collection('skills').doc(skillId));

      // Delete all sessions for this skill
      final sessions = await _usersRef
          .doc(userId)
          .collection('sessions')
          .where('skillId', isEqualTo: skillId)
          .get();

      for (var doc in sessions.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
    } catch (e) {
      throw Exception('Failed to delete skill: $e');
    }
  }

  /// Fetches all skills for a user as a stream
  Stream<QuerySnapshot> getSkillsStream(String userId) {
    return _usersRef
        .doc(userId)
        .collection('skills')
        .orderBy('createdAt')
        .snapshots();
  }

  /// Fetches all skills for a user (one-time)
  Future<List<Skill>> getSkills(String userId) async {
    final snapshot = await _usersRef
        .doc(userId)
        .collection('skills')
        .orderBy('createdAt')
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return Skill(
        id: data['id'] ?? '',
        name: data['name'] ?? '',
        emoji: data['emoji'],
        totalHours: (data['totalHours'] ?? 0).toDouble(),
      );
    }).toList();
  }

  // --- Session Logging Methods ---

  /// Logs a new practice session for a specific skill
  Future<void> logSession({
    required String userId,
    required Session session,
  }) async {
    try {
      await _usersRef
          .doc(userId)
          .collection('sessions')
          .doc(session.id)
          .set({
        'id': session.id,
        'skillId': session.skillId,
        'skillName': session.skillName,
        'durationHours': session.durationHours,
        'startTime': Timestamp.fromDate(session.startTime),
        'endTime': Timestamp.fromDate(session.endTime),
        'notes': session.notes,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to log session: $e');
    }
  }

  /// Updates an existing session
  Future<void> updateSession({
    required String userId,
    required Session session,
  }) async {
    try {
      await _usersRef
          .doc(userId)
          .collection('sessions')
          .doc(session.id)
          .update({
        'skillId': session.skillId,
        'skillName': session.skillName,
        'durationHours': session.durationHours,
        'startTime': Timestamp.fromDate(session.startTime),
        'endTime': Timestamp.fromDate(session.endTime),
        'notes': session.notes,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update session: $e');
    }
  }

  /// Deletes a session
  Future<void> deleteSession({
    required String userId,
    required String sessionId,
  }) async {
    try {
      await _usersRef
          .doc(userId)
          .collection('sessions')
          .doc(sessionId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete session: $e');
    }
  }

  /// Fetches all sessions for a user as a stream
  Stream<QuerySnapshot> getSessionsStream(String userId) {
    return _usersRef
        .doc(userId)
        .collection('sessions')
        .orderBy('startTime', descending: true)
        .snapshots();
  }

  /// Fetches all sessions for a user (one-time)
  Future<List<Session>> getSessions(String userId) async {
    final snapshot = await _usersRef
        .doc(userId)
        .collection('sessions')
        .orderBy('startTime', descending: true)
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return Session(
        id: data['id'] ?? '',
        skillId: data['skillId'] ?? '',
        skillName: data['skillName'] ?? '',
        durationHours: (data['durationHours'] ?? 0).toDouble(),
        startTime: (data['startTime'] as Timestamp).toDate(),
        endTime: (data['endTime'] as Timestamp).toDate(),
        notes: data['notes'] ?? '',
      );
    }).toList();
  }

  /// Fetches sessions for a specific skill as a stream
  Stream<QuerySnapshot> getSkillSessionsStream(String userId, String skillId) {
    return _usersRef
        .doc(userId)
        .collection('sessions')
        .where('skillId', isEqualTo: skillId)
        .orderBy('startTime', descending: true)
        .snapshots();
  }

  /// Migrates data from local storage to Firestore
  Future<void> migrateLocalData({
    required String userId,
    required List<Skill> skills,
    required List<Session> sessions,
  }) async {
    try {
      final batch = _db.batch();

      // Create skills
      for (var skill in skills) {
        batch.set(
          _usersRef.doc(userId).collection('skills').doc(skill.id),
          {
            'id': skill.id,
            'name': skill.name,
            'emoji': skill.emoji,
            'totalHours': skill.totalHours,
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          },
        );
      }

      // Create sessions
      for (var session in sessions) {
        batch.set(
          _usersRef.doc(userId).collection('sessions').doc(session.id),
          {
            'id': session.id,
            'skillId': session.skillId,
            'skillName': session.skillName,
            'durationHours': session.durationHours,
            'startTime': Timestamp.fromDate(session.startTime),
            'endTime': Timestamp.fromDate(session.endTime),
            'notes': session.notes,
            'createdAt': FieldValue.serverTimestamp(),
          },
        );
      }

      await batch.commit();
    } catch (e) {
      throw Exception('Failed to migrate data: $e');
    }
  }
}

// Provider for the FirestoreService instance
final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService();
});