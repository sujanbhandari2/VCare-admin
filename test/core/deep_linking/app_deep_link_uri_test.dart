import 'package:flutter_test/flutter_test.dart';
import 'package:vcare_admin/core/deep_linking/app_deep_link_uri.dart';

void main() {
  group('AppDeepLinkUri', () {
    const hosts = [
      'qa-admin.vitafyhealth.com',
      'qa-admin.vcareadvocacy.com',
    ];

    test('allows listed https hosts', () {
      expect(
        AppDeepLinkUri.isAllowedAdminPortalUri(
          Uri.parse('https://qa-admin.vitafyhealth.com/cases/1'),
          hosts,
        ),
        isTrue,
      );
      expect(
        AppDeepLinkUri.isAllowedAdminPortalUri(
          Uri.parse('https://QA-ADMIN.vcareadvocacy.com/tagged-notes'),
          hosts,
        ),
        isTrue,
      );
    });

    test('rejects unknown hosts', () {
      expect(
        AppDeepLinkUri.isAllowedAdminPortalUri(
          Uri.parse('https://evil.example.com/cases/1'),
          hosts,
        ),
        isFalse,
      );
    });

    test('allows path-only uris for in-app redirects', () {
      expect(
        AppDeepLinkUri.isAllowedAdminPortalUri(
          Uri.parse('/cases/abc'),
          hosts,
        ),
        isTrue,
      );
    });

    test('toAppPath keeps path and query', () {
      expect(
        AppDeepLinkUri.toAppPath(
          Uri.parse(
            'https://qa-admin.vitafyhealth.com/tagged-notes?token=abc',
          ),
        ),
        '/tagged-notes?token=abc',
      );
      expect(
        AppDeepLinkUri.toAppPath(
          Uri.parse(
            'https://qa-admin.vitafyhealth.com/tagged-notes/admin?token=abc',
          ),
        ),
        '/tagged-notes/admin?token=abc',
      );
      expect(
        AppDeepLinkUri.toAppPath(
          Uri.parse('https://qa-admin.vitafyhealth.com/cases/1'),
        ),
        '/cases/1',
      );
    });
  });
}
