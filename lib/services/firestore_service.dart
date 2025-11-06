import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

// This will generate the provider
part 'firestore_service.g.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Reference to the 'users' collection
  late final CollectionReference _usersRef;
  
  FirestoreService() {
    _usersRef = _db.collection('users').withConverter<Map<String, dynamic>>(
          fromFirestore: (snapshot, _) => snapshot.data()!,
          toFirestore: (data, _) => data,
        );
  }

  // --- User Methods ---

  /// Creates a new user document in Firestore after sign-up
  Future<void> createUser(String userId, String email, String initialSkill) async {
    await _usersRef.doc(userId).set({
      'uid': userId,
      'email': email,
      'createdAt': FieldValue.serverTimestamp(),
      'skills': {
        initialSkill: {
          'name': initialSkill,
          'totalHours': 0,
          'milestones': [10, 100, 1000, 5000, 10000], // Example milestones
        }
      },
    });
  }

  /// Fetches a user's document as a stream (for live updates)
  Stream<DocumentSnapshot<Map<String, dynamic>>> getUserStream(String userId) {
    return _usersRef.doc(userId).snapshots();
  }

  // --- Session Logging Methods ---

  /// Logs a new practice session for a specific skill
  Future<void> logSession({
    required String userId,
    required String skillName,
    required double hours,
    String? notes,
  }) async {
    final userRef = _usersRef.doc(userId);
    final sessionRef = userRef.collection('sessions').doc(); // New session doc

    // Use a transaction to safely update total hours and add session log
    await _db.runTransaction((transaction) async {
      // 1. Update the total hours in the user's skill map
      transaction.update(userRef, {
        'skills.$skillName.totalHours': FieldValue.increment(hours),
      });

      // 2. Create the new session log document
      transaction.set(sessionRef, {
        'skillName': skillName,
        'hours': hours,
        'timestamp': FieldValue.serverTimestamp(),
        'notes': notes ?? '',
      });
    });
    
    // TODO: Update streak logic here
  }

  /// Fetches all sessions for a user (for the session log)
  Stream<QuerySnapshot> getSessionsStream(String userId) {
    return _usersRef
        .doc(userId)
        .collection('sessions')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }
}

// Provider for the FirestoreService instance
@Riverpod(keepAlive: true)
FirestoreService firestoreService(FirestoreServiceRef ref) {
  return FirestoreService();
}

// Provider to get the current user's data stream
// This is pure gold: it auto-handles auth state
@Riverpod(keepAlive: true)
Stream<DocumentSnapshot<Map<String, dynamic>>> userDocStream(UserDocStreamRef ref) {
  final authService = ref.watch(authServiceProvider);
  final userId = authService.currentUser?.uid;

  if (userId == null) {
    return Stream.error('User not logged in');
  }
  
  return ref.watch(firestoreServiceProvider).getUserStream(userId);
}