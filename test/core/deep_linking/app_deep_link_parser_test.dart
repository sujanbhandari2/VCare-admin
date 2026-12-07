import 'package:flutter_test/flutter_test.dart';
import 'package:vcare_admin/core/deep_linking/app_deep_link_intent.dart';
import 'package:vcare_admin/core/deep_linking/app_deep_link_parser.dart';

void main() {
  group('AppDeepLinkParser', () {
    test('parses case assignee links', () {
      final intent = AppDeepLinkParser.parse(
        Uri.parse(
          'https://qa-admin.vitafyhealth.com/cases/b00b3a8e-f004-469c-9063-4872a30f7874',
        ),
      );

      expect(intent, isA<CaseAssigneeDeepLink>());
      expect(
        (intent as CaseAssigneeDeepLink).caseId,
        'b00b3a8e-f004-469c-9063-4872a30f7874',
      );
    });

    test('parses path-only case links', () {
      final intent = AppDeepLinkParser.parse(
        Uri.parse('/cases/b00b3a8e-f004-469c-9063-4872a30f7874'),
      );

      expect(intent, isA<CaseAssigneeDeepLink>());
    });

    test('ignores case create path', () {
      expect(
        AppDeepLinkParser.parse(Uri.parse('/cases/create')),
        isNull,
      );
    });

    test('parses tagged notes links with token', () {
      final intent = AppDeepLinkParser.parse(
        Uri.parse(
          'https://qa-admin.vitafyhealth.com/tagged-notes?token=abc.def.ghi',
        ),
      );

      expect(intent, isA<TaggedNoteDeepLink>());
      expect((intent as TaggedNoteDeepLink).token, 'abc.def.ghi');
    });

    test('parses tagged notes audience variant with token', () {
      final intent = AppDeepLinkParser.parse(
        Uri.parse(
          'https://qa-admin.vitafyhealth.com/tagged-notes/admin?token=abc.def.ghi',
        ),
      );

      expect(intent, isA<TaggedNoteDeepLink>());
      expect((intent as TaggedNoteDeepLink).token, 'abc.def.ghi');
    });

    test('rejects tagged notes without token', () {
      expect(
        AppDeepLinkParser.parse(
          Uri.parse('https://qa-admin.vitafyhealth.com/tagged-notes'),
        ),
        isNull,
      );
    });

    test('rejects unknown paths', () {
      expect(
        AppDeepLinkParser.parse(
          Uri.parse('https://qa-admin.vitafyhealth.com/clients/1'),
        ),
        isNull,
      );
    });

    test('looksLikeUuid validates uuid shape', () {
      expect(
        AppDeepLinkParser.looksLikeUuid(
          'b00b3a8e-f004-469c-9063-4872a30f7874',
        ),
        isTrue,
      );
      expect(AppDeepLinkParser.looksLikeUuid('not-a-uuid'), isFalse);
    });
  });
}
