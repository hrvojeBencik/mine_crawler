enum FeedbackType {
  bug('Bug Report', 'Something isn\'t working'),
  feature('Feature Request', 'I\'d like to see...'),
  general('General Feedback', 'Thoughts or suggestions');

  const FeedbackType(this.label, this.hint);

  final String label;
  final String hint;
}
