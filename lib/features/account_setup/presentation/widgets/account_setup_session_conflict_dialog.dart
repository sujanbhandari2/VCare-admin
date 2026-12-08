import 'package:flutter/material.dart';

import 'package:vcare_admin/core/styles/app_theme.dart';
import 'package:vcare_admin/shared/utils/extension_functions.dart';
import 'package:vcare_admin/shared/widgets/app_button.dart';

/// Shown after setup succeeds while a different account is still signed in.
class AccountSetupSessionConflictDialog extends StatelessWidget {
  const AccountSetupSessionConflictDialog({
    super.key,
    required this.signedInName,
    required this.signedInEmail,
    required this.onLogoutAndSignIn,
    required this.onContinue,
  });

  final String signedInName;
  final String signedInEmail;
  final VoidCallback onLogoutAndSignIn;
  final VoidCallback onContinue;

  /// Non-dismissible; the caller handles both actions.
  static Future<void> show(
    BuildContext context, {
    required String signedInName,
    required String signedInEmail,
    required VoidCallback onLogoutAndSignIn,
    required VoidCallback onContinue,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      useRootNavigator: true,
      builder: (_) => AccountSetupSessionConflictDialog(
        signedInName: signedInName,
        signedInEmail: signedInEmail,
        onLogoutAndSignIn: onLogoutAndSignIn,
        onContinue: onContinue,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final label = signedInName.isNotEmpty ? signedInName : signedInEmail;
    final continueLabel = label.isNotEmpty ? 'Continue as $label' : 'Continue';

    return PopScope(
      canPop: false,
      child: Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: context.theme.colorScheme.surface,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Another account is signed in',
                textAlign: TextAlign.center,
                style: context.textTheme.semibold14,
              ),
              const SizedBox(height: 12),
              Text(
                signedInEmail.isNotEmpty
                    ? 'You are currently signed in as $label ($signedInEmail). '
                          'Log out to sign in with your new account, or continue '
                          'with the current session.'
                    : 'Log out to sign in with your new account, or continue '
                          'with the current session.',
                textAlign: TextAlign.center,
                style: context.textTheme.regular12,
              ),
              const SizedBox(height: 20),
              AppButton.elevated(
                onPressed: onLogoutAndSignIn,
                height: 40,
                padding: EdgeInsets.zero,
                text: 'Log out and sign in',
                uppercase: false,
              ),
              const SizedBox(height: 10),
              AppButton.outlined(
                onPressed: onContinue,
                height: 40,
                padding: EdgeInsets.zero,
                text: continueLabel,
                uppercase: false,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
