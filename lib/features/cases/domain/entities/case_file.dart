import 'package:vcare_admin/features/cases/domain/entities/case_attached_file.dart';

/// A file attached to a referral case.
class CaseFile implements CaseAttachedFileLike {
  const CaseFile({
    required this.id,
    required this.name,
    required this.uploadedAt,
    this.type = '',
    this.size = '',
    this.uploadedBy = '',
    this.url,
    this.previewLink,
  });

  @override
  final String id;
  @override
  final String name;
  final String type;
  final String size;
  final String uploadedAt;
  final String uploadedBy;
  final String? url;
  @override
  final String? previewLink;

  @override
  String? get storageUrl => url;
}
