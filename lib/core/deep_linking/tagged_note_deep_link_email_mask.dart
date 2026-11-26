/// Masks an email for tagged-note mismatch UI.
///
/// Shows the first 2 and last 2 characters of the local part, with the middle
/// replaced by `*`, and keeps the full domain after `@`.
///
/// Example: `sujan+member@vitafyhealth.com` → `su*******er@vitafyhealth.com`
String maskTaggedNoteEmail(String email) {
  final trimmed = email.trim();
  final at = trimmed.indexOf('@');
  if (at <= 0 || at == trimmed.length - 1) {
    return trimmed;
  }

  final local = trimmed.substring(0, at);
  final domain = trimmed.substring(at + 1);

  if (local.length <= 4) {
    final visible = local.length <= 2 ? local : local.substring(0, 2);
    final stars = '*' * (local.length - visible.length).clamp(1, local.length);
    return '$visible$stars@$domain';
  }

  final prefix = local.substring(0, 2);
  final suffix = local.substring(local.length - 2);
  final stars = '*' * (local.length - 4);
  return '$prefix$stars$suffix@$domain';
}
