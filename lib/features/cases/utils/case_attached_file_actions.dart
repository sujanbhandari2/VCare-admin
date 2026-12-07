import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vcare_admin/features/cases/domain/entities/case_attached_file.dart';
import 'package:vcare_admin/features/cases/presentation/providers/case_repository_provider.dart';
import 'package:vcare_admin/features/cases/presentation/widgets/case_attached_file_preview_dialog.dart';
import 'package:vcare_admin/features/cases/utils/case_attached_file_save.dart';
import 'package:vcare_admin/features/cases/utils/case_attached_file_utils.dart';
import 'package:vcare_admin/features/documents/utils/documents_utils.dart'
    show isDocumentNetworkUrl;
import 'package:vcare_admin/shared/utils/logger.dart';
import 'package:vcare_admin/shared/widgets/vcare_toast.dart';

Future<Uint8List?> fetchCaseAttachedFileBytes(
  WidgetRef ref,
  CaseAttachedFileLike file, {
  bool download = false,
}) async {
  final fileId = file.id.trim();
  if (fileId.isEmpty) return null;

  final response = await ref
      .read(caseFileRepositoryProvider)
      .downloadFileContent(fileId, download: download);

  return response.when(
    failure: (_) => null,
    success: (data) => data.isEmpty ? null : Uint8List.fromList(data),
  );
}

/// Opens an image attachment in the in-app preview dialog.
Future<void> previewCaseAttachedImageInApp(
  BuildContext context,
  WidgetRef ref, {
  required CaseAttachedFileLike file,
}) async {
  if (!file.isImageAttachment || !file.canOpenAttachment) return;

  final previewUrl = file.networkPreviewUrl ?? file.viewUrl.trim();
  Uint8List? bytes;
  if (file.prefersAuthenticatedImageLoad) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (loaderContext) => const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: CircularProgressIndicator(),
          ),
        ),
      ),
    );
    bytes = await fetchCaseAttachedFileBytes(ref, file, download: false);
    if (context.mounted) {
      Navigator.of(context, rootNavigator: true).pop();
    }
  }

  final canPreview = bytes != null ||
      (previewUrl.isNotEmpty && isDocumentNetworkUrl(previewUrl));
  if (!canPreview) {
    if (!context.mounted) return;
    context.showVcareToast(
      title: 'Could not preview ${file.name}',
      variant: VcareToastVariant.destructive,
    );
    return;
  }

  if (!context.mounted) return;
  await CaseAttachedFilePreviewDialog.show(
    context,
    name: file.name,
    url: previewUrl,
    cacheKey: 'case-file:${file.id}',
    imageBytes: bytes,
  );
}

/// View: image → in-app preview; other types → download flow.
Future<void> viewCaseAttachedFile(
  BuildContext context,
  WidgetRef ref, {
  required CaseAttachedFileLike file,
}) async {
  if (!file.canOpenAttachment) return;

  if (file.isImageAttachment) {
    await previewCaseAttachedImageInApp(context, ref, file: file);
    return;
  }

  await downloadAndOpenCaseAttachedFile(context, ref, file: file);
}

/// Downloads via `GET /files/:id/content`, saves locally, and opens with the system app.
Future<bool> downloadAndOpenCaseAttachedFile(
  BuildContext context,
  WidgetRef ref, {
  required CaseAttachedFileLike file,
}) async {
  final fileId = file.id.trim();
  if (fileId.isEmpty) {
    if (context.mounted) {
      context.showVcareToast(
        title: 'Could not download ${file.name}',
        variant: VcareToastVariant.destructive,
      );
    }
    return false;
  }

  final response = await ref
      .read(caseFileRepositoryProvider)
      .downloadFileContent(fileId, download: true);
  if (!context.mounted) return false;

  String? errorMessage;
  final bytes = response.when<Uint8List?>(
    failure: (error) {
      errorMessage = error.message;
      Logger.logRaw('Download failed for ${file.name} ($fileId): $error');
      return null;
    },
    success: (data) => data.isEmpty ? null : Uint8List.fromList(data),
  );

  if (bytes == null) {
    context.showVcareToast(
      title: 'Could not download ${file.name}',
      description: errorMessage ?? 'The file is empty.',
      variant: VcareToastVariant.destructive,
    );
    return false;
  }

  try {
    final saved = await saveCaseAttachedFileBytes(
      fileName: file.name,
      bytes: bytes,
    );
    final openResult = await openSavedCaseAttachedFile(saved);
    if (!context.mounted) return openResult != CaseAttachedFileOpenResult.failed;

    switch (openResult) {
      case CaseAttachedFileOpenResult.opened:
        context.showVcareToast(
          title: 'Downloaded ${saved.fileName}',
          description: 'Saved to ${saved.path}',
          variant: VcareToastVariant.success,
        );
      case CaseAttachedFileOpenResult.savedNoApp:
        context.showVcareToast(
          title: 'Downloaded ${saved.fileName}',
          description: 'Saved to ${saved.path}. No app could open it.',
          variant: VcareToastVariant.success,
        );
      case CaseAttachedFileOpenResult.failed:
        context.showVcareToast(
          title: 'Could not open ${file.name}',
          variant: VcareToastVariant.destructive,
        );
        return false;
    }
    return true;
  } catch (error) {
    Logger.logRaw('Saving/opening ${file.name} failed: $error');
    if (!context.mounted) return false;
    context.showVcareToast(
      title: 'Could not save ${file.name}',
      description: error.toString(),
      variant: VcareToastVariant.destructive,
    );
    return false;
  }
}

@Deprecated('Use downloadAndOpenCaseAttachedFile')
Future<bool> downloadCaseAttachedFileToShare(
  BuildContext context,
  WidgetRef ref, {
  required CaseAttachedFileLike file,
}) =>
    downloadAndOpenCaseAttachedFile(context, ref, file: file);