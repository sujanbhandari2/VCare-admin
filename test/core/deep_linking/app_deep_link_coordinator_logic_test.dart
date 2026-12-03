import 'package:flutter_test/flutter_test.dart';
import 'package:vcare_admin/core/deep_linking/app_deep_link_intent.dart';
import 'package:vcare_admin/core/deep_linking/app_deep_link_parser.dart';
import 'package:vcare_admin/core/deep_linking/app_deep_link_uri.dart';
import 'package:vcare_admin/core/deep_linking/tagged_note_deep_link_email_mask.dart';

/// Lightweight branch coverage for coordinator decision helpers without
/// spinning up Riverpod / platform channels.
void main() {
  group('deep link coordinator decision helpers', () {
    test('assignee intent is produced only for allowed host + cases path', () {
      const hosts = ['qa-admin.vitafyhealth.com'];
      final uri = Uri.parse(
        'https://qa-admin.vitafyhealth.com/cases/b00b3a8e-f004-469c-9063-4872a30f7874',
      );

      expect(AppDeepLinkUri.isAllowedAdminPortalUri(uri, hosts), isTrue);
      final intent = AppDeepLinkParser.parse(uri);
      expect(intent, isA<CaseAssigneeDeepLink>());
    });

    test('blocked host never yields a navigable intent for coordinator', () {
      const hosts = ['qa-admin.vitafyhealth.com'];
      final uri = Uri.parse(
        'https://evil.example.com/cases/b00b3a8e-f004-469c-9063-4872a30f7874',
      );

      expect(AppDeepLinkUri.isAllowedAdminPortalUri(uri, hosts), isFalse);
    });

    test('email mismatch uses product mask for dialog copy', () {
      const tagged = 'sujan+member@vitafyhealth.com';
      const session = 'other@vitafyhealth.com';
      expect(session.toLowerCase() == tagged.toLowerCase(), isFalse);
      expect(
        maskTaggedNoteEmail(tagged),
        'su********er@vitafyhealth.com',
      );
    });

    test('tagged note intent carries token for later consume', () {
      final intent = AppDeepLinkParser.parse(
        Uri.parse(
          'https://qa-admin.vcareadvocacy.com/tagged-notes?token=tok.en.value',
        ),
      );
      expect(intent, isA<TaggedNoteDeepLink>());
      expect((intent as TaggedNoteDeepLink).token, 'tok.en.value');
    });
  });
}
