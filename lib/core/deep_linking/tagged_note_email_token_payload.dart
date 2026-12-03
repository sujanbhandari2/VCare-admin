import 'dart:convert';

/// Unsigned decode of a tagged-note email JWT payload.
///
/// Signature verification is done by the backend via
/// `GET tagged-notes/context`. This decode only extracts claims needed for
/// email matching and navigation after the API accepts the token.
class TaggedNoteEmailTokenPayload {
  const TaggedNoteEmailTokenPayload({
    required this.tenantId,
    required this.caseId,
    required this.entryNoteId,
    required this.taggedEmail,
    required this.type,
  });

  final String tenantId;
  final String caseId;
  final String entryNoteId;
  final String taggedEmail;
  final String type;

  static const expectedType = 'tagged_note_email';

  static TaggedNoteEmailTokenPayload? tryDecode(String token) {
    final parts = token.split('.');
    if (parts.length < 2) return null;

    try {
      final normalized = base64Url.normalize(parts[1]);
      final json =
          jsonDecode(utf8.decode(base64Url.decode(normalized)))
              as Map<String, dynamic>;
      final tenantId = json['tenantId']?.toString().trim() ?? '';
      final caseId = json['caseId']?.toString().trim() ?? '';
      final entryNoteId = json['entryNoteId']?.toString().trim() ?? '';
      final taggedEmail = json['taggedEmail']?.toString().trim() ?? '';
      final type = json['type']?.toString().trim() ?? '';

      if (caseId.isEmpty || entryNoteId.isEmpty || taggedEmail.isEmpty) {
        return null;
      }

      return TaggedNoteEmailTokenPayload(
        tenantId: tenantId,
        caseId: caseId,
        entryNoteId: entryNoteId,
        taggedEmail: taggedEmail,
        type: type,
      );
    } catch (_) {
      return null;
    }
  }
}
