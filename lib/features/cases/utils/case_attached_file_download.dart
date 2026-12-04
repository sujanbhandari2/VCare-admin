import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vcare_admin/features/cases/domain/entities/case_attached_file.dart';
import 'package:vcare_admin/features/cases/domain/entities/case_file.dart';
import 'package:vcare_admin/features/cases/domain/entities/case_note.dart';
import 'package:vcare_admin/features/cases/utils/case_attached_file_actions.dart';

export 'package:vcare_admin/features/cases/utils/case_attached_file_actions.dart'
    show
        downloadAndOpenCaseAttachedFile,
        downloadCaseAttachedFileToShare,
        fetchCaseAttachedFileBytes,
        previewCaseAttachedImageInApp,
        viewCaseAttachedFile;

Future<void> openCaseAttachedFile(
  BuildContext context,
  WidgetRef ref, {
  required CaseAttachedFileLike file,
}) =>
    downloadAndOpenCaseAttachedFile(context, ref, file: file);

Future<void> openCaseNoteFile(
  BuildContext context,
  WidgetRef ref, {
  required CaseNoteFile file,
}) =>
    downloadAndOpenCaseAttachedFile(context, ref, file: file);

Future<void> openCaseFile(
  BuildContext context,
  WidgetRef ref, {
  required CaseFile file,
}) =>
    downloadAndOpenCaseAttachedFile(context, ref, file: file);