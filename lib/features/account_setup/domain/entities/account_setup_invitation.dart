/// Invitation details carried by the account-setup link.
class AccountSetupInvitation {
  const AccountSetupInvitation({
    required this.token,
    this.email,
    this.fullName,
    this.tenantName,
  });

  final String token;
  final String? email;
  final String? fullName;
  final String? tenantName;

  bool get hasToken => token.trim().isNotEmpty;

  bool get hasIdentity =>
      (email?.trim().isNotEmpty ?? false) ||
      (fullName?.trim().isNotEmpty ?? false);

  /// Initials for the avatar, falling back to the email's first letter.
  String get initials {
    final name = fullName?.trim() ?? '';
    if (name.isNotEmpty) {
      final parts = name.split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
      final list = parts.toList(growable: false);
      if (list.length >= 2) {
        return '${list.first[0]}${list.last[0]}'.toUpperCase();
      }
      return list.first[0].toUpperCase();
    }
    final mail = email?.trim() ?? '';
    if (mail.isNotEmpty) return mail[0].toUpperCase();
    return '?';
  }
}
