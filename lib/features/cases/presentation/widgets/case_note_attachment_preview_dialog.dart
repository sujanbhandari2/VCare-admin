export 'package:vcare_admin/features/cases/presentation/widgets/case_attached_file_preview_dialog.dart';
export 'package:vcare_admin/features/cases/presentation/widgets/case_attached_file_download_dialog.dart'
    show showCaseAttachedFileDownloadDialog;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vcare_admin/features/cases/domain/entities/case_note.dart';
import 'package:vcare_admin/features/cases/presentation/widgets/case_attached_file_download_dialog.dart';

Future<void> showCaseNoteAttachmentDownloadDialog(
  BuildContext context,
  WidgetRef ref, {
  required CaseNoteFile file,
}) =>
    showCaseAttachedFileDownloadDialog(context, ref, file: file);