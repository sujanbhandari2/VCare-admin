import 'package:flutter/material.dart';

import 'package:vcare_admin/core/styles/vcare_theme.dart';
import 'package:vcare_admin/features/account_setup/domain/entities/account_setup_invitation.dart';
/// Initials avatar with the invitee's name, email and optional tenant.
class AccountSetupInvitationHeader extends StatelessWidget {
  const AccountSetupInvitationHeader({super.key, required this.invitation});

  final AccountSetupInvitation invitation;

  @override
  Widget build(BuildContext context) {
    final vcare = context.vcare;
    final fullName = invitation.fullName?.trim() ?? '';
    final email = invitation.email?.trim() ?? '';
    final tenantName = invitation.tenantName?.trim() ?? '';

    return Column(
      children: [
        CircleAvatar(
          radius: 36,
          backgroundColor: vcare.primary.withValues(alpha: 0.12),
          child: Text(
            invitation.initials,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: vcare.primary,
            ),
          ),
        ),
        if (fullName.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            fullName,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
        ],
        if (email.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            email,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: vcare.mutedForeground),
          ),
        ],
        if (tenantName.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text.rich(
            TextSpan(
              style: TextStyle(fontSize: 12, color: vcare.mutedForeground),
              children: [
                const TextSpan(text: 'Joining '),
                TextSpan(
                  text: tenantName,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}
