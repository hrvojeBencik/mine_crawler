import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

enum ToastType { success, error, info }

class AppToast {
  AppToast._();

  static void success(BuildContext context, String message, {IconData? icon}) {
    _show(context, message, ToastType.success, icon: icon);
  }

  static void error(BuildContext context, String message, {IconData? icon}) {
    _show(context, message, ToastType.error, icon: icon);
  }

  static void info(BuildContext context, String message, {IconData? icon}) {
    _show(context, message, ToastType.info, icon: icon);
  }

  static void _show(
    BuildContext context,
    String message,
    ToastType type, {
    IconData? icon,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();

    final accentColor = switch (type) {
      ToastType.success => AppColors.success,
      ToastType.error => AppColors.error,
      ToastType.info => AppColors.primary,
    };

    final defaultIcon = switch (type) {
      ToastType.success => Icons.check_circle_rounded,
      ToastType.error => Icons.error_rounded,
      ToastType.info => Icons.info_rounded,
    };

    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon ?? defaultIcon,
                color: accentColor,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.1,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF1C2444),
        behavior: SnackBarBehavior.floating,
        elevation: 8,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: accentColor.withValues(alpha: 0.25),
            width: 1,
          ),
        ),
        duration: const Duration(seconds: 3),
        dismissDirection: DismissDirection.horizontal,
      ),
    );
  }
}
