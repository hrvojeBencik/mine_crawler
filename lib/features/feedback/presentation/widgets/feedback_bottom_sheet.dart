import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/enums/feedback_type.dart';
import '../../domain/repositories/feedback_repository.dart';

class FeedbackBottomSheet extends StatefulWidget {
  const FeedbackBottomSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => BlocProvider.value(
        value: context.read<AuthBloc>(),
        child: const FeedbackBottomSheet(),
      ),
    );
  }

  @override
  State<FeedbackBottomSheet> createState() => _FeedbackBottomSheetState();
}

class _FeedbackBottomSheetState extends State<FeedbackBottomSheet> {
  final _messageController = TextEditingController();
  final _repository = getIt<FeedbackRepository>();
  final _analytics = getIt<AnalyticsService>();

  FeedbackType _selectedType = FeedbackType.bug;
  bool _isSubmitting = false;
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _messageController.addListener(() {
      final hasText = _messageController.text.trim().isNotEmpty;
      if (hasText != _hasText) setState(() => _hasText = hasText);
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final message = _messageController.text.trim();
    if (message.isEmpty) return;

    final userId = context.read<AuthBloc>().state.user?.uid ?? 'anonymous';

    setState(() => _isSubmitting = true);

    try {
      await _repository.submitFeedback(
        userId: userId,
        type: _selectedType,
        message: message,
      );

      await _analytics.logFeedbackSubmitted(type: _selectedType.name);

      if (mounted) {
        Navigator.pop(context);
        AppToast.success(context, 'Thanks for your feedback!');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        AppToast.error(context, 'Failed to send. Please try again.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHandle(),
          const SizedBox(height: 16),
          _buildTitle(),
          const SizedBox(height: 20),
          _buildTypeSelector(),
          const SizedBox(height: 20),
          _buildMessageField(),
          const SizedBox(height: 20),
          _buildSubmitButton(),
        ],
      ),
    );
  }

  Widget _buildHandle() {
    return Center(
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: AppColors.textTertiary.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return Text('Send Feedback', style: context.textTheme.headlineMedium);
  }

  Widget _buildTypeSelector() {
    return Wrap(
      spacing: 8,
      children: FeedbackType.values.map((type) {
        final isSelected = type == _selectedType;
        return ChoiceChip(
          label: Text(type.label),
          selected: isSelected,
          onSelected: (_) => setState(() => _selectedType = type),
          selectedColor: AppColors.primary.withValues(alpha: 0.2),
          backgroundColor: AppColors.backgroundLight,
          side: BorderSide(
            color: isSelected ? AppColors.primary : AppColors.cardBorder,
          ),
          labelStyle: context.textTheme.labelLarge?.copyWith(
            color: isSelected ? AppColors.primary : AppColors.textSecondary,
          ),
          showCheckmark: false,
        );
      }).toList(),
    );
  }

  Widget _buildMessageField() {
    return TextField(
      controller: _messageController,
      maxLines: 5,
      maxLength: 500,
      textCapitalization: TextCapitalization.sentences,
      style: context.textTheme.bodyLarge,
      decoration: InputDecoration(
        hintText: _selectedType.hint,
        hintStyle: context.textTheme.bodyLarge?.copyWith(
          color: AppColors.textTertiary,
        ),
        filled: true,
        fillColor: AppColors.backgroundLight,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary),
        ),
        counterStyle: context.textTheme.bodySmall,
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: _isSubmitting || !_hasText ? null : _submit,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: _isSubmitting
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppColors.textPrimary,
                ),
              )
            : Text(
                'Submit',
                style: context.textTheme.labelLarge?.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
      ),
    );
  }
}
