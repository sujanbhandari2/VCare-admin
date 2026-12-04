import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import 'package:vcare_admin/core/styles/vcare_theme.dart';
import 'package:vcare_admin/features/cases/domain/entities/case_note.dart';
import 'package:vcare_admin/features/cases/presentation/widgets/case_note_attachment_preview_dialog.dart';
import 'package:vcare_admin/features/cases/presentation/widgets/case_note_file_image.dart';
import 'package:vcare_admin/features/cases/presentation/widgets/case_note_mention_content.dart';
import 'package:vcare_admin/features/cases/presentation/widgets/case_status_chip.dart';
import 'package:vcare_admin/features/cases/utils/case_attached_file_download.dart';
import 'package:vcare_admin/features/cases/utils/case_note_file_utils.dart';
import 'package:vcare_admin/features/cases/utils/case_note_status_audit.dart';
import 'package:vcare_admin/features/cases/utils/case_utils.dart';
import 'package:vcare_admin/core/styles/vcare_radius.dart';
import 'package:vcare_admin/shared/utils/extension_functions.dart';
import 'package:vcare_admin/shared/widgets/common_image.dart';
import 'package:vcare_admin/shared/widgets/vcare_cached_image.dart';

/// Shared height for status chip, access icon, and row actions on a note card.
const double kCaseNoteMetaControlHeight = 22;

/// Circular avatar used by note rows and the note composer.
class CaseNoteAvatar extends StatelessWidget {
  const CaseNoteAvatar({
    super.key,
    required this.initials,
    this.imageUrl,
    this.isComposer = false,
  });

  final String initials;
  final String? imageUrl;
  final bool isComposer;

  static const double _size = 36;

  @override
  Widget build(BuildContext context) {
    final tone = isComposer ? context.vcare.secondary : context.vcare.primary;
    final fallback = _InitialsFill(
      initials: initials,
      tone: tone,
      size: _size,
    );

    final url = imageUrl?.trim() ?? '';
    final Widget child;
    if (url.isUrl) {
      child = VCareCachedImage(
        imageUrl: url,
        fit: BoxFit.cover,
        fadeInDuration: Duration.zero,
        errorWidget: fallback,
        placeholder: fallback,
      );
    } else if (url.isNotEmpty) {
      child = CommonImage(
        assetsOrUrlOrPath: url,
        width: _size,
        height: _size,
        fit: BoxFit.cover,
      );
    } else {
      child = fallback;
    }

    return ClipOval(
      child: SizedBox(
        width: _size,
        height: _size,
        child: child,
      ),
    );
  }
}

class _InitialsFill extends StatelessWidget {
  const _InitialsFill({
    required this.initials,
    required this.tone,
    required this.size,
  });

  final String initials;
  final Color tone;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.12),
        shape: BoxShape.circle,
      ),
      child: Text(
        initials.trim().isEmpty ? '?' : initials,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: tone,
        ),
      ),
    );
  }
}

/// A single note: author, timestamp, status, body, attachments, and actions.
class CaseNoteCard extends StatelessWidget {
  const CaseNoteCard({
    super.key,
    required this.note,
    this.readOnly = false,
    this.isTogglingAccess = false,
    this.actionsEnabled = true,
    this.highlighted = false,
    this.onEdit,
    this.onDelete,
    this.onToggleAccess,
  });

  final CaseNote note;

  /// Hides all mutating actions, e.g. notes shown from a cloned source case.
  final bool readOnly;
  final bool isTogglingAccess;
  final bool actionsEnabled;
  final bool highlighted;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onToggleAccess;

  @override
  Widget build(BuildContext context) {
    final vcare = context.vcare;
    final showActions = !readOnly && (note.canEdit || note.canDelete);
    final showWorkflowMeta =
        !note.isSystemGenerated && !isSystemCaseNoteSource(note.source);
    final isPublic = isPublicNoteAccessType(note.accessType);
    final canToggleAccessInline =
        showWorkflowMeta && note.canEdit && !readOnly && onToggleAccess != null;

    final card = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CaseNoteAvatar(
          initials: note.authorInitials,
          imageUrl: note.authorProfilePreviewLink,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          formatNoteAuthorDisplayName(note.authorName),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.2,
                            color: vcare.foreground,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          formatNoteTimestamp(note.createdAt),
                          style: TextStyle(
                            fontSize: 11,
                            color: vcare.mutedForeground,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (showWorkflowMeta || showActions) ...[
                    const SizedBox(width: 6),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        if (showWorkflowMeta && note.status != null)
                          CaseStatusChip(
                            status: note.status!,
                            useNotePalette: true,
                          ),
                        if (showWorkflowMeta) ...[
                          const SizedBox(width: 4),
                          if (canToggleAccessInline)
                            CaseNoteAccessEyeButton(
                              isPublic: isPublic,
                              isBusy: isTogglingAccess,
                              size: kCaseNoteMetaControlHeight,
                              onToggle: actionsEnabled && !isTogglingAccess
                                  ? onToggleAccess
                                  : null,
                            )
                          else
                            CaseNoteAccessIndicator(isPublic: isPublic),
                        ],
                        if (showActions) ...[
                          const SizedBox(width: 2),
                          SizedBox(
                            height: kCaseNoteMetaControlHeight,
                            child: Center(
                              child: _CaseNoteActionsMenu(
                                note: note,
                                enabled: actionsEnabled,
                                onEdit: onEdit,
                                onDelete: onDelete,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              CaseNoteMentionContent(content: note.content, tags: note.tags),
              if (note.files.isNotEmpty) ...[
                const SizedBox(height: 8),
                CaseNoteFileLinks(files: note.files),
              ],
            ],
          ),
        ),
      ],
    );

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      padding: highlighted ? const EdgeInsets.all(8) : EdgeInsets.zero,
      decoration: BoxDecoration(
        color: highlighted
            ? vcare.primary.withValues(alpha: 0.08)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: highlighted
              ? vcare.primary.withValues(alpha: 0.35)
              : Colors.transparent,
        ),
      ),
      child: card,
    );
  }
}

enum _CaseNoteMenuAction { edit, delete }

class _CaseNoteActionsMenu extends StatelessWidget {
  const _CaseNoteActionsMenu({
    required this.note,
    required this.enabled,
    this.onEdit,
    this.onDelete,
  });

  final CaseNote note;
  final bool enabled;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final vcare = context.vcare;
    final canEdit = note.canEdit && enabled && onEdit != null;
    final canDelete = note.canDelete && enabled && onDelete != null;

    return PopupMenuButton<_CaseNoteMenuAction>(
      padding: EdgeInsets.zero,
      offset: const Offset(0, 4),
      shape: RoundedRectangleBorder(borderRadius: VCareRadius.lgAll),
      enabled: canEdit || canDelete,
      onSelected: (value) {
        switch (value) {
          case _CaseNoteMenuAction.edit:
            onEdit?.call();
          case _CaseNoteMenuAction.delete:
            onDelete?.call();
        }
      },
      itemBuilder: (context) => [
        if (note.canEdit)
          PopupMenuItem(
            value: _CaseNoteMenuAction.edit,
            enabled: canEdit,
            child: const Row(
              children: [
                Icon(LucideIcons.pencil, size: 14),
                SizedBox(width: 8),
                Text('Edit'),
              ],
            ),
          ),
        if (note.canDelete)
          PopupMenuItem(
            value: _CaseNoteMenuAction.delete,
            enabled: canDelete,
            child: Row(
              children: [
                Icon(LucideIcons.trash2, size: 14, color: vcare.destructive),
                const SizedBox(width: 8),
                Text('Delete', style: TextStyle(color: vcare.destructive)),
              ],
            ),
          ),
      ],
      icon: Icon(
        LucideIcons.moreVertical,
        size: 16,
        color: vcare.mutedForeground,
      ),
      style: IconButton.styleFrom(
        minimumSize: const Size(28, 28),
        maximumSize: const Size(28, 28),
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }
}

/// Read-only public/private glyph beside the note status (web list item pill).
class CaseNoteAccessIndicator extends StatelessWidget {
  const CaseNoteAccessIndicator({super.key, required this.isPublic});

  final bool isPublic;

  @override
  Widget build(BuildContext context) {
    final vcare = context.vcare;

    return SizedBox(
      height: kCaseNoteMetaControlHeight,
      child: Center(
        child: Tooltip(
          message: isPublic
              ? 'Public — visible to external parties'
              : 'Private — internal only',
          child: _CaseNoteAccessIconShell(
            isPublic: isPublic,
            child: Icon(
              isPublic ? LucideIcons.eye : LucideIcons.eyeOff,
              size: 14,
              color: isPublic ? vcare.primaryScale.s700 : vcare.mutedForeground,
            ),
          ),
        ),
      ),
    );
  }
}

class _CaseNoteAccessIconShell extends StatelessWidget {
  const _CaseNoteAccessIconShell({
    required this.isPublic,
    required this.child,
  });

  final bool isPublic;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final vcare = context.vcare;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isPublic ? vcare.primaryScale.s100 : vcare.muted,
        borderRadius: VCareRadius.fullAll,
      ),
      child: child,
    );
  }
}

/// Toggles a note between internal-only and externally visible.
class CaseNoteAccessEyeButton extends StatelessWidget {
  const CaseNoteAccessEyeButton({
    super.key,
    required this.isPublic,
    this.onToggle,
    this.isBusy = false,
    this.size = 28,
  });

  final bool isPublic;
  final VoidCallback? onToggle;
  final bool isBusy;
  final double size;

  @override
  Widget build(BuildContext context) {
    final vcare = context.vcare;

    if (isBusy) {
      return SizedBox(
        width: size,
        height: size,
        child: const Center(
          child: SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }

    final iconColor =
        isPublic ? vcare.primaryScale.s700 : vcare.mutedForeground;

    if (size <= kCaseNoteMetaControlHeight) {
      return SizedBox(
        height: size,
        child: Center(
          child: Tooltip(
            message: isPublic
                ? 'Public — visible to external parties'
                : 'Private — internal only',
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onToggle,
                borderRadius: VCareRadius.fullAll,
                child: _CaseNoteAccessIconShell(
                  isPublic: isPublic,
                  child: Icon(
                    isPublic ? LucideIcons.eye : LucideIcons.eyeOff,
                    size: 14,
                    color: iconColor,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Tooltip(
      message: isPublic
          ? 'Public — visible to external parties'
          : 'Private — internal only',
      child: _CaseNoteActionButton(
        icon: isPublic ? LucideIcons.eye : LucideIcons.eyeOff,
        color: isPublic ? vcare.primary : vcare.mutedForeground,
        onPressed: onToggle,
        size: size,
      ),
    );
  }
}

class _CaseNoteActionButton extends StatelessWidget {
  const _CaseNoteActionButton({
    required this.icon,
    this.color,
    this.onPressed,
    this.size = 28,
  });

  final IconData icon;
  final Color? color;
  final VoidCallback? onPressed;
  final double size;

  @override
  Widget build(BuildContext context) {
    final vcare = context.vcare;

    return IconButton(
      onPressed: onPressed,
      icon: Icon(icon, size: 14),
      visualDensity: VisualDensity.compact,
      style: IconButton.styleFrom(
        minimumSize: Size(size, size),
        maximumSize: Size(size, size),
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        foregroundColor: color ?? vcare.mutedForeground,
      ),
    );
  }
}

/// Attachment chips rendered inline under a note body.
class CaseNoteFileLinks extends StatelessWidget {
  const CaseNoteFileLinks({super.key, required this.files});

  final List<CaseNoteFile> files;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: [
        for (final file in files) _CaseNoteFileLink(file: file),
      ],
    );
  }
}

class _CaseNoteFileLink extends ConsumerWidget {
  const _CaseNoteFileLink({required this.file});

  final CaseNoteFile file;

  static const double _thumbSize = 48;

  Future<void> _onTap(BuildContext context, WidgetRef ref) async {
    if (file.isImageAttachment) {
      await previewCaseAttachedImageInApp(context, ref, file: file);
      return;
    }

    if (!file.canOpenAttachment) return;

    await showCaseNoteAttachmentDownloadDialog(context, ref, file: file);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isImage = file.isImageAttachment;
    final canOpen = isImage
        ? file.networkPreviewUrl != null ||
            file.prefersAuthenticatedImageLoad ||
            file.canOpenAttachment
        : file.canOpenAttachment;
    final vcare = context.vcare;
    final linkColor = canOpen ? vcare.primary : vcare.foreground;

    if (isImage) {
      return InkWell(
        onTap: () => _onTap(context, ref),
        borderRadius: VCareRadius.lgAll,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 220),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            border: Border.all(color: vcare.border),
            borderRadius: VCareRadius.lgAll,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: VCareRadius.mdAll,
                child: SizedBox(
                  width: _thumbSize,
                  height: _thumbSize,
                  child: CaseNoteFileImage(
                    file: file,
                    width: _thumbSize,
                    height: _thumbSize,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  file.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: linkColor,
                  ),
                ),
              ),
              const SizedBox(width: 4),
            ],
          ),
        ),
      );
    }

    return InkWell(
      onTap: canOpen ? () => _onTap(context, ref) : null,
      borderRadius: VCareRadius.smAll,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(LucideIcons.paperclip, size: 12, color: linkColor),
          const SizedBox(width: 4),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 180),
            child: Text(
              file.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: linkColor,
                decoration: canOpen ? TextDecoration.underline : null,
                decorationColor: linkColor,
              ),
            ),
          ),
          if (canOpen) ...[
            const SizedBox(width: 4),
            Icon(LucideIcons.download, size: 12, color: linkColor),
          ],
        ],
      ),
    );
  }
}
