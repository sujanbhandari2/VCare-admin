import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import 'package:vcare_admin/core/styles/vcare_radius.dart';
import 'package:vcare_admin/core/styles/vcare_theme.dart';
import 'package:vcare_admin/features/cases/domain/entities/case_attached_file.dart';
import 'package:vcare_admin/features/cases/utils/case_attached_file_actions.dart';
import 'package:vcare_admin/shared/utils/extension_functions.dart';

/// Download prompt for non-image case attachments.
Future<void> showCaseAttachedFileDownloadDialog(
  BuildContext context,
  WidgetRef ref, {
  required CaseAttachedFileLike file,
}) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => _CaseAttachedFileDownloadDialog(
      file: file,
      parentContext: context,
    ),
  );
}

class _CaseAttachedFileDownloadDialog extends ConsumerStatefulWidget {
  const _CaseAttachedFileDownloadDialog({
    required this.file,
    required this.parentContext,
  });

  final CaseAttachedFileLike file;
  final BuildContext parentContext;

  @override
  ConsumerState<_CaseAttachedFileDownloadDialog> createState() =>
      _CaseAttachedFileDownloadDialogState();
}

class _CaseAttachedFileDownloadDialogState
    extends ConsumerState<_CaseAttachedFileDownloadDialog> {
  bool _downloading = false;

  Future<void> _onDownload() async {
    setState(() => _downloading = true);
    final success = await downloadAndOpenCaseAttachedFile(
      widget.parentContext,
      ref,
      file: widget.file,
    );
    if (!mounted) return;
    setState(() => _downloading = false);
    if (success) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vcare = context.vcare;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: VCareRadius.xlAll),
      title: Text(
        widget.file.name,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      content: Text(
        "This file can't be previewed in the app. Download to open it on your device.",
        style: TextStyle(
          fontSize: 14,
          color: vcare.mutedForeground,
        ),
      ),
      actions: [
        TextButton(
          onPressed: _downloading ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _downloading ? null : _onDownload,
          style: FilledButton.styleFrom(
            backgroundColor: vcare.primary,
            foregroundColor: context.theme.colorScheme.onPrimary,
          ),
          child: _downloading
              ? SizedBox(
                  width: 72,
                  height: 20,
                  child: Center(
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: context.theme.colorScheme.onPrimary,
                      ),
                    ),
                  ),
                )
              : const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(LucideIcons.download, size: 14),
                    SizedBox(width: 8),
                    Text('Download'),
                  ],
                ),
        ),
      ],
    );
  }
}