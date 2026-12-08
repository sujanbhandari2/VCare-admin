import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import 'package:vcare_admin/app/router/app_router.dart';
import 'package:vcare_admin/core/styles/vcare_theme.dart';
import 'package:vcare_admin/features/account/presentation/widgets/account_password_requirements.dart';
import 'package:vcare_admin/features/account_setup/domain/entities/account_setup_invitation.dart';
import 'package:vcare_admin/features/account_setup/presentation/providers/account_setup_state_provider.dart';
import 'package:vcare_admin/features/account_setup/presentation/widgets/account_setup_invitation_header.dart';
import 'package:vcare_admin/features/account_setup/presentation/widgets/account_setup_session_conflict_dialog.dart';
import 'package:vcare_admin/features/auth/domain/auth_forgot_validators.dart';
import 'package:vcare_admin/features/auth/presentation/providers/admin_auth_session_provider.dart';
import 'package:vcare_admin/features/auth/presentation/providers/user_logged_in_state_provider.dart';
import 'package:vcare_admin/features/auth/presentation/widgets/login_shared_widgets.dart';
import 'package:vcare_admin/features/tenant_branding/presentation/providers/tenant_branding_state_provider.dart';
import 'package:vcare_admin/shared/session/user_session_cleanup.dart';
import 'package:vcare_admin/shared/utils/extension_functions.dart';
import 'package:vcare_admin/shared/widgets/vcare_toast.dart';

/// Admin account activation from an invitation link (password only).
///
/// Mobile counterpart of the web console `AccountSetupScreen`; Google sign-up
/// is intentionally not offered here.
class AccountSetupScreen extends ConsumerStatefulWidget {
  const AccountSetupScreen({
    super.key,
    this.token,
    this.email,
    this.fullName,
    this.tenantName,
  });

  final String? token;
  final String? email;
  final String? fullName;
  final String? tenantName;

  @override
  ConsumerState<AccountSetupScreen> createState() => _AccountSetupScreenState();
}

class _AccountSetupScreenState extends ConsumerState<AccountSetupScreen> {
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String? _error;

  AccountSetupInvitation get _invitation => AccountSetupInvitation(
    token: widget.token?.trim() ?? '',
    email: widget.email,
    fullName: widget.fullName,
    tenantName: widget.tenantName,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(accountSetupStateProvider.notifier).reset();
    });
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _clearLocalSession() async {
    await ref.read(adminAuthSessionProvider.notifier).clearSession();
    await ref.read(tenantBrandingStateProvider.notifier).resetToDefaults();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _error = null);

    final invitation = _invitation;
    if (!invitation.hasToken) {
      setState(() => _error = 'Invitation link is missing or invalid.');
      return;
    }

    final passwordError = AuthPasswordValidator.validateStrength(
      _passwordController.text,
    );
    if (passwordError != null) {
      setState(() => _error = passwordError);
      return;
    }

    if (_confirmPasswordController.text.isEmpty) {
      setState(() => _error = 'Please confirm your password');
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      setState(() => _error = 'Passwords do not match');
      return;
    }

    await ref
        .read(accountSetupStateProvider.notifier)
        .acceptInvitation(
          token: invitation.token,
          password: _passwordController.text,
          onCompleted: (success) {
            if (!mounted) return;
            if (success) {
              unawaited(_onSetupComplete());
              return;
            }
            setState(() {
              _error =
                  ref.read(accountSetupStateProvider).error ??
                  'Failed to set up account';
            });
          },
        );
  }

  Future<void> _onSetupComplete() async {
    final hasExistingSession = ref.read(userLoggedInStateProvider);

    if (!hasExistingSession) {
      await _clearLocalSession();
      if (!mounted) return;
      context.showVcareToast(
        title: 'Account setup complete',
        description: 'You can now sign in with your account.',
        variant: VcareToastVariant.success,
      );
      context.goNamed(AppRouter.login.toPathName);
      return;
    }

    final sessionUser = ref.read(adminAuthSessionProvider).user;
    context.showVcareToast(
      title: 'Account setup complete',
      description: 'Your account is ready. Choose how to continue.',
      variant: VcareToastVariant.success,
    );
    await AccountSetupSessionConflictDialog.show(
      context,
      signedInName: sessionUser?.displayName == sessionUser?.email
          ? ''
          : (sessionUser?.displayName ?? ''),
      signedInEmail: sessionUser?.email ?? '',
      onLogoutAndSignIn: _logoutAndSignIn,
      onContinue: _continueExistingSession,
    );
  }

  Future<void> _logoutAndSignIn() async {
    Navigator.of(context, rootNavigator: true).pop();
    await clearUserSession(ref);
    await ref.read(tenantBrandingStateProvider.notifier).resetToDefaults();
    if (!mounted) return;
    context.goNamed(AppRouter.login.toPathName);
  }

  void _continueExistingSession() {
    Navigator.of(context, rootNavigator: true).pop();
    context.goNamed(AppRouter.home.toPathName);
  }

  void _goToLogin() {
    context.goNamed(AppRouter.login.toPathName);
  }

  Widget _errorBanner(BuildContext context, String message) {
    final vcare = context.vcare;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: vcare.destructive.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: vcare.destructive.withValues(alpha: 0.25)),
      ),
      child: Text(
        message,
        style: TextStyle(fontSize: 13, color: vcare.destructive),
      ),
    );
  }

  Widget _lockPrefix(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 12, right: 8),
      child: Icon(
        LucideIcons.lock,
        size: 18,
        color: context.vcare.mutedForeground,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final setupState = ref.watch(accountSetupStateProvider);
    final vcare = context.vcare;
    final invitation = _invitation;
    final missingToken = !invitation.hasToken;
    final submitting = setupState.submitting;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Theme.of(context).brightness == Brightness.dark
            ? Brightness.light
            : Brightness.dark,
      ),
      child: Scaffold(
        body: LoginShell(
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: Column(
                  children: [
                    Text(
                      'Set up your account',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      invitation.hasIdentity
                          ? 'Confirm your account details and create a password to finish setup.'
                          : 'Create a password to finish setting up your account.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: vcare.mutedForeground,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              if (missingToken)
                _errorBanner(context, 'Invitation link is missing or invalid.')
              else ...[
                if (invitation.hasIdentity) ...[
                  AccountSetupInvitationHeader(invitation: invitation),
                  const SizedBox(height: 24),
                ],
                if (_error != null) ...[
                  _errorBanner(context, _error!),
                  const SizedBox(height: 12),
                ],
                Text(
                  'CREATE PASSWORD',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                    color: vcare.mutedForeground,
                  ),
                ),
                const SizedBox(height: 12),
                LoginTextField(
                  controller: _passwordController,
                  obscureText: true,
                  hint: 'Create a password',
                  textCapitalization: TextCapitalization.none,
                  autocorrect: false,
                  enabled: !submitting,
                  prefix: _lockPrefix(context),
                  onChanged: (_) => setState(() => _error = null),
                ),
                const SizedBox(height: 12),
                LoginTextField(
                  controller: _confirmPasswordController,
                  obscureText: true,
                  hint: 'Confirm your password',
                  textCapitalization: TextCapitalization.none,
                  autocorrect: false,
                  enabled: !submitting,
                  prefix: _lockPrefix(context),
                  onChanged: (_) {
                    if (_error != null) setState(() => _error = null);
                  },
                ),
                const SizedBox(height: 12),
                AccountPasswordRequirements(password: _passwordController.text),
                const SizedBox(height: 16),
                LoginPrimaryButton(
                  label: submitting ? 'Setting up account…' : 'Complete setup',
                  loading: submitting,
                  onPressed: submitting ? null : _submit,
                ),
              ],
              const SizedBox(height: 16),
              Text.rich(
                TextSpan(
                  style: TextStyle(fontSize: 14, color: vcare.mutedForeground),
                  children: [
                    const TextSpan(text: 'Already have an account? '),
                    WidgetSpan(
                      alignment: PlaceholderAlignment.baseline,
                      baseline: TextBaseline.alphabetic,
                      child: TextButton(
                        onPressed: _goToLogin,
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          'Sign in',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: vcare.primary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
