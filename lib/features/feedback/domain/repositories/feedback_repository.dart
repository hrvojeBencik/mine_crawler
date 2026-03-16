import '../enums/feedback_type.dart';

abstract class FeedbackRepository {
  /// Submits user feedback to the backend.
  Future<void> submitFeedback({
    required String userId,
    required FeedbackType type,
    required String message,
  });
}
