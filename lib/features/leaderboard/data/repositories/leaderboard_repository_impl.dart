import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/leaderboard_entry.dart';
import '../../domain/repositories/leaderboard_repository.dart';

@LazySingleton(as: LeaderboardRepository)
class LeaderboardRepositoryImpl implements LeaderboardRepository {
  final FirebaseFirestore _firestore;

  LeaderboardRepositoryImpl() : _firestore = FirebaseFirestore.instance;

  CollectionReference get _leaderboards =>
      _firestore.collection('leaderboards');

  @override
  Future<void> submitScore(LeaderboardEntry entry) async {
    final docRef = _leaderboards.doc(entry.docId);
    final existing = await docRef.get();

    // Only write if no existing entry or new score is higher.
    if (existing.exists) {
      final existingScore =
          (existing.data()! as Map<String, dynamic>)['score'] as int;
      if (entry.score <= existingScore) return;
    }

    await docRef.set({
      'uid': entry.uid,
      'username': entry.username,
      'score': entry.score,
      'mode': entry.mode,
      'classicSize': entry.classicSize,
      'timestamp': Timestamp.fromDate(entry.timestamp),
    });
  }

  @override
  Future<List<LeaderboardEntry>> getTopScores({
    required String mode,
    String? classicSize,
    int limit = 50,
  }) async {
    Query query = _leaderboards.where('mode', isEqualTo: mode);

    if (classicSize != null) {
      query = query.where('classicSize', isEqualTo: classicSize);
    }

    query = query.orderBy('score', descending: true).limit(limit);

    final snapshot = await query.get();
    return snapshot.docs.map((doc) => _fromFirestore(doc)).toList();
  }

  @override
  Future<List<LeaderboardEntry>> getUserBestScores({
    required String uid,
    int limit = 10,
  }) async {
    final snapshot = await _leaderboards
        .where('uid', isEqualTo: uid)
        .orderBy('score', descending: true)
        .limit(limit)
        .get();

    return snapshot.docs.map((doc) => _fromFirestore(doc)).toList();
  }

  @override
  Future<void> updateUsername({
    required String uid,
    required String newUsername,
  }) async {
    final snapshot =
        await _leaderboards.where('uid', isEqualTo: uid).get();

    if (snapshot.docs.isEmpty) return;

    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      batch.update(doc.reference, {'username': newUsername});
    }
    await batch.commit();
  }

  LeaderboardEntry _fromFirestore(QueryDocumentSnapshot doc) {
    final data = doc.data()! as Map<String, dynamic>;
    return LeaderboardEntry(
      uid: data['uid'] as String,
      username: data['username'] as String,
      score: data['score'] as int,
      mode: data['mode'] as String,
      classicSize: data['classicSize'] as String?,
      timestamp: (data['timestamp'] as Timestamp).toDate(),
    );
  }
}
