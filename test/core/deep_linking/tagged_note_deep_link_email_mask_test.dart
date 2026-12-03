import 'package:flutter_test/flutter_test.dart';
import 'package:vcare_admin/core/deep_linking/tagged_note_deep_link_email_mask.dart';

void main() {
  group('maskTaggedNoteEmail', () {
    test('masks local part keeping first 2 and last 2', () {
      // sujan+member = 12 chars → su + 8 stars + er
      expect(
        maskTaggedNoteEmail('sujan+member@vitafyhealth.com'),
        'su********er@vitafyhealth.com',
      );
    });

    test('keeps full domain', () {
      expect(
        maskTaggedNoteEmail('ab@vitafyhealth.com'),
        contains('@vitafyhealth.com'),
      );
    });

    test('handles short local parts', () {
      expect(maskTaggedNoteEmail('ab@x.com'), 'ab*@x.com');
      expect(maskTaggedNoteEmail('abc@x.com'), 'ab*@x.com');
      expect(maskTaggedNoteEmail('abcd@x.com'), 'ab**@x.com');
      expect(maskTaggedNoteEmail('abcde@x.com'), 'ab*de@x.com');
    });

    test('returns invalid email unchanged', () {
      expect(maskTaggedNoteEmail('not-an-email'), 'not-an-email');
    });
  });
}
