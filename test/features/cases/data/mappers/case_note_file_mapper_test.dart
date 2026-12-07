import 'package:flutter_test/flutter_test.dart';

import 'package:vcare_admin/features/cases/data/mappers/case_note_mapper.dart';
import 'package:vcare_admin/features/cases/data/models/case_note_model.dart';
import 'package:vcare_admin/features/cases/domain/entities/case_note.dart';
import 'package:vcare_admin/features/cases/utils/case_note_file_utils.dart';

void main() {
  group('CaseNoteFileModelMapper', () {
    test('parses previewLink and maps it for viewing', () {
      final model = CaseNoteFileModel.fromJson({
        'id': 'file-1',
        'name': 'photo.jpg',
        'url': 'uploads/cases/photo.jpg',
        'previewLink': 'https://cdn.example.com/presigned/photo.jpg',
      });

      final entity = model.toEntity(hostBaseUrl: 'https://api.example.com/');

      expect(
        entity.previewLink,
        'https://cdn.example.com/presigned/photo.jpg',
      );
      expect(entity.networkPreviewUrl, entity.previewLink);
      expect(entity.viewUrl, entity.previewLink);
      expect(entity.url, 'uploads/cases/photo.jpg');
      expect(entity.prefersAuthenticatedImageLoad, isFalse);
    });

    test('falls back to authenticated content when preview is missing', () {
      final model = CaseNoteFileModel.fromJson({
        'id': 'file-2',
        'name': 'scan.png',
        'url': 'uploads/cases/scan.png',
      });

      final CaseNoteFile entity =
          model.toEntity(hostBaseUrl: 'https://api.example.com/');

      expect(entity.previewLink, isNull);
      expect(entity.networkPreviewUrl, isNull);
      expect(entity.prefersAuthenticatedImageLoad, isTrue);
    });

    test('accepts imagePreviewLink alias', () {
      final model = CaseNoteFileModel.fromJson({
        'id': 'file-3',
        'name': 'photo.webp',
        'url': 'uploads/cases/photo.webp',
        'imagePreviewLink': 'https://cdn.example.com/presigned/photo.webp',
      });

      final entity = model.toEntity(hostBaseUrl: 'https://api.example.com/');

      expect(entity.previewLink, 'https://cdn.example.com/presigned/photo.webp');
    });
  });
}