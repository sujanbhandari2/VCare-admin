import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:vcare_admin/core/styles/app_theme.dart';
import 'package:vcare_admin/shared/utils/extension_functions.dart';
import 'package:vcare_admin/shared/widgets/app_button.dart';

/// Prompt when a tagged-note deep link targets a different account email.
class CaseTaggedNoteAccountMismatchDialog extends StatelessWidget {
  const CaseTaggedNoteAccountMismatchDialog({
    super.key,
    required this.maskedEmail,
    this.onCancel,
    this.onSignOut,
  });

  final String maskedEmail;
  final VoidCallback? onCancel;
  final VoidCallback? onSignOut;

  static Future<void> show(
    BuildContext context, {
    required String maskedEmail,
    VoidCallback? onCancel,
    VoidCallback? onSignOut,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      useSafeArea: false,
      useRootNavigator: true,
      barrierColor: context.theme.dividerColor.withValues(alpha: 0.15),
      builder: (_) => CaseTaggedNoteAccountMismatchDialog(
        maskedEmail: maskedEmail,
        onCancel: onCancel,
        onSignOut: onSignOut,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      backgroundColor: context.theme.colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'This case is not associated with this account',
              textAlign: TextAlign.center,
              style: context.textTheme.semibold14,
            ),
            const SizedBox(height: 12),
            Text(
              'Login with this account ($maskedEmail) to view the tagged note.',
              textAlign: TextAlign.center,
              style: context.textTheme.regular12,
            ),
            const SizedBox(height: 20),
            Text(
              'To view this action logout and login with associate account',
              textAlign: TextAlign.center,
              style: context.textTheme.regular12?.copyWith(
                color: context.theme.colorScheme.onSurface.withValues(
                  alpha: 0.65,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: AppButton.outlined(
                      onPressed: () {
                        if (context.canPop()) context.pop();
                        onCancel?.call();
                      },
                      height: 36,
                      padding: EdgeInsets.zero,
                      text: context.appLocalization.cancel,
                      uppercase: false,
                    ),
                  ),
                  Expanded(
                    child: AppButton.elevated(
                      onPressed: () {
                        if (context.canPop()) context.pop();
                        onSignOut?.call();
                      },
                      height: 36,
                      padding: EdgeInsets.zero,
                      text: 'Sign out',
                      uppercase: false,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
