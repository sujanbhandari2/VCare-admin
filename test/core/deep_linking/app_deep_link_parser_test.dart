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

    test('parses account setup links with preview fields', () {
      final intent = AppDeepLinkParser.parse(
        Uri.parse(
          'https://qa-admin.vitafyhealth.com/account-setup?token=TvqB1rTGkMGHJp5ltFVc8Qhn7KuiejdWrbacMlc4be-I3yxA2n6gtEt4JQM1SXzQ&email=sujan%2B19%40vitafyhealth.com&fullName=Sujan+Kane',
        ),
      );

      expect(intent, isA<AccountSetupDeepLink>());
      final link = intent as AccountSetupDeepLink;
      expect(
        link.token,
        'TvqB1rTGkMGHJp5ltFVc8Qhn7KuiejdWrbacMlc4be-I3yxA2n6gtEt4JQM1SXzQ',
      );
      expect(link.email, 'sujan+19@vitafyhealth.com');
      expect(link.fullName, 'Sujan Kane');
      expect(link.tenantName, isNull);
    });

    test('account setup falls back to firstName and lastName', () {
      final intent = AppDeepLinkParser.parse(
        Uri.parse(
          'https://qa-admin.vitafyhealth.com/account-setup?token=abc&firstName=Sujan&lastName=Kane',
        ),
      );

      expect((intent as AccountSetupDeepLink).fullName, 'Sujan Kane');
    });

    test('rejects account setup without token', () {
      expect(
        AppDeepLinkParser.parse(
          Uri.parse('https://qa-admin.vitafyhealth.com/account-setup'),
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
