import 'package:flutter_test/flutter_test.dart';

import 'package:vcare_admin/features/cases/data/mappers/case_file_mapper.dart';
import 'package:vcare_admin/features/cases/data/models/case_file_model.dart';
import 'package:vcare_admin/features/cases/utils/case_file_utils.dart';

void main() {
  group('CaseFileModelMapper', () {
    test('keeps storage url and maps previewLink for viewing', () {
      final model = CaseFileModel.fromJson({
        'id': 'file-1',
        'name': 'fw9.pdf',
        'url': 'test/fw9-00080b2a-fc92-45c0-91d3-46151f2081f6.pdf',
        'previewLink': 'https://cdn.example.com/presigned/fw9.pdf',
        'createdAt': '2026-01-01T00:00:00.000Z',
      });

      final entity = model.toEntity(hostBaseUrl: 'https://api.example.com/');

      expect(entity.url, 'test/fw9-00080b2a-fc92-45c0-91d3-46151f2081f6.pdf');
      expect(entity.previewLink, 'https://cdn.example.com/presigned/fw9.pdf');
      expect(entity.launchableUrl, entity.previewLink);
      expect(entity.canOpenAttachment, isTrue);
    });

    test('can open via file id when only storage url is present', () {
      final model = CaseFileModel.fromJson({
        'id': 'file-2',
        'name': 'scan.png',
        'url': 'uploads/cases/scan.png',
      });

      final entity = model.toEntity(hostBaseUrl: 'https://api.example.com/');

      expect(entity.previewLink, isNull);
      expect(entity.launchableUrl, isNull);
      expect(entity.canOpenAttachment, isTrue);
    });
  });
}