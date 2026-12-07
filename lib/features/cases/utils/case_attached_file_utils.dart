import 'package:vcare_admin/features/cases/domain/entities/case_attached_file.dart';
import 'package:vcare_admin/features/documents/utils/documents_utils.dart';

/// Shared view/download helpers for case files and note attachments.
extension CaseAttachedFileDisplay on CaseAttachedFileLike {
  String get viewUrl {
    final preview = previewLink?.trim();
    if (preview != null && preview.isNotEmpty) return preview;
    return storageUrl?.trim() ?? '';
  }

  String? get networkPreviewUrl {
    final preview = previewLink?.trim();
    if (preview != null && preview.isNotEmpty && isDocumentNetworkUrl(preview)) {
      return preview;
    }
    return null;
  }

  bool get isImageAttachment => isDocumentImage(viewUrl, name);

  bool get prefersAuthenticatedImageLoad =>
      isImageAttachment &&
      id.trim().isNotEmpty &&
      networkPreviewUrl == null;

  String? get launchableUrl {
    final preview = networkPreviewUrl;
    if (preview != null) return preview;

    final stored = storageUrl?.trim() ?? '';
    if (stored.isNotEmpty && isDocumentNetworkUrl(stored)) {
      return stored;
    }
    return null;
  }

  bool get canOpenAttachment {
    if (launchableUrl != null) return true;
    return id.trim().isNotEmpty;
  }
}