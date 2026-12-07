import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import 'package:vcare_admin/core/styles/vcare_theme.dart';
import 'package:vcare_admin/features/cases/domain/entities/case_file.dart';
import 'package:vcare_admin/features/cases/presentation/widgets/case_note_file_image.dart';
import 'package:vcare_admin/features/cases/utils/case_attached_file_download.dart';
import 'package:vcare_admin/features/cases/utils/case_file_utils.dart';
import 'package:vcare_admin/shared/utils/date_format_utils.dart';
import 'package:vcare_admin/core/styles/vcare_radius.dart';

/// File row with view / download / delete actions.
class CaseFileRow extends ConsumerStatefulWidget {
  const CaseFileRow({
    super.key,
    required this.file,
    this.onDelete,
  });

  final CaseFile file;
  final VoidCallback? onDelete;

  @override
  ConsumerState<CaseFileRow> createState() => _CaseFileRowState();
}

class _CaseFileRowState extends ConsumerState<CaseFileRow> {
  bool _downloading = false;

  CaseFile get file => widget.file;

  Future<void> _viewFile(BuildContext context) async {
    if (!file.canOpenAttachment) return;

    if (file.isImageAttachment) {
      await previewCaseAttachedImageInApp(context, ref, file: file);
      return;
    }

    await _downloadFile(context);
  }

  Future<void> _downloadFile(BuildContext context) async {
    if (!file.canOpenAttachment || _downloading) return;

    setState(() => _downloading = true);
    await downloadAndOpenCaseAttachedFile(context, ref, file: file);
    if (mounted) {
      setState(() => _downloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vcare = context.vcare;
    final canOpen = file.canOpenAttachment;
    final isImage = file.isImageAttachment;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: vcare.card,
        borderRadius: VCareRadius.xlAll,
        border: Border.all(color: vcare.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            if (isImage)
              ClipRRect(
                borderRadius: VCareRadius.lgAll,
                child: SizedBox(
                  width: 40,
                  height: 40,
                  child: CaseNoteFileImage(
                    file: file,
                    width: 40,
                    height: 40,
                    fit: BoxFit.cover,
                  ),
                ),
              )
            else
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: context.vcare.primary.withValues(alpha: 0.1),
                  borderRadius: VCareRadius.lgAll,
                ),
                child: Icon(
                  LucideIcons.fileText,
                  size: 16,
                  color: context.vcare.primary,
                ),
              ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: canOpen ? () => _viewFile(context) : null,
                    child: Text(
                      file.name,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: canOpen ? vcare.foreground : null,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    [
                      if (file.uploadedBy.trim().isNotEmpty) file.uploadedBy,
                      if (file.uploadedAt.trim().isNotEmpty)
                        formatDisplayDateString(file.uploadedAt),
                      if (file.size.trim().isNotEmpty) file.size,
                    ].join(' · '),
                    style: TextStyle(
                      fontSize: 11,
                      color: vcare.mutedForeground,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
                enabled: !_downloading,
                padding: EdgeInsets.zero,
                icon: _downloading
                    ? SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: vcare.primary,
                        ),
                      )
                    : Icon(
                        LucideIcons.moreVertical,
                        size: 16,
                        color: vcare.mutedForeground,
                      ),
                onSelected: (value) {
                  if (value == 'view') {
                    _viewFile(context);
                  } else if (value == 'download') {
                    _downloadFile(context);
                  } else if (value == 'delete') {
                    widget.onDelete?.call();
                  }
                },
                itemBuilder: (context) => [
                  if (canOpen && isImage)
                    const PopupMenuItem(
                      value: 'view',
                      child: Row(
                        children: [
                          Icon(LucideIcons.eye, size: 16),
                          SizedBox(width: 8),
                          Text('View'),
                        ],
                      ),
                    ),
                  if (canOpen)
                    const PopupMenuItem(
                      value: 'download',
                      child: Row(
                        children: [
                          Icon(LucideIcons.download, size: 16),
                          SizedBox(width: 8),
                          Text('Download'),
                        ],
                      ),
                    ),
                  if (widget.onDelete != null)
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(LucideIcons.trash2, size: 16, color: Colors.red),
                          SizedBox(width: 8),
                          Text('Delete', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}