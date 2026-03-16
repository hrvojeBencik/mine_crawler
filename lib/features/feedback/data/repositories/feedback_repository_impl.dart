import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';

import '../../domain/enums/feedback_type.dart';
import '../../domain/repositories/feedback_repository.dart';

@LazySingleton(as: FeedbackRepository)
class FeedbackRepositoryImpl implements FeedbackRepository {
  final FirebaseFirestore _firestore;

  FeedbackRepositoryImpl() : _firestore = FirebaseFirestore.instance;

  @override
  Future<void> submitFeedback({
    required String userId,
    required FeedbackType type,
    required String message,
  }) async {
    await _firestore.collection('feedback').add({
      'userId': userId,
      'type': type.name,
      'message': message,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }
}
