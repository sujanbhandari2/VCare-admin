import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:vcare_admin/core/deep_linking/tagged_note_email_token_payload.dart';

String _tokenFor(Map<String, dynamic> payload) {
  final header = base64Url.encode(utf8.encode('{"alg":"none"}'));
  final body = base64Url.encode(utf8.encode(jsonEncode(payload)));
  return '$header.$body.sig';
}

void main() {
  group('TaggedNoteEmailTokenPayload', () {
    test('decodes tagged note claims', () {
      final token = _tokenFor({
        'tenantId': 'tenant-1',
        'caseId': 'case-1',
        'entryNoteId': 'note-1',
        'taggedEmail': 'sujan+member@vitafyhealth.com',
        'type': 'tagged_note_email',
      });

      final payload = TaggedNoteEmailTokenPayload.tryDecode(token);
      expect(payload, isNotNull);
      expect(payload!.caseId, 'case-1');
      expect(payload.entryNoteId, 'note-1');
      expect(payload.taggedEmail, 'sujan+member@vitafyhealth.com');
      expect(payload.tenantId, 'tenant-1');
      expect(payload.type, 'tagged_note_email');
    });

    test('returns null for malformed tokens', () {
      expect(TaggedNoteEmailTokenPayload.tryDecode('not-a-jwt'), isNull);
      expect(TaggedNoteEmailTokenPayload.tryDecode('a.b'), isNull);
    });
  });
}
