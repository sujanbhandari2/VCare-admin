import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import 'package:vcare_admin/core/styles/vcare_radius.dart';
import 'package:vcare_admin/core/styles/vcare_theme.dart';
import 'package:vcare_admin/shared/widgets/vcare_cached_image.dart';

/// In-app image preview for case files and note attachments.
class CaseAttachedFilePreviewDialog extends StatelessWidget {
  const CaseAttachedFilePreviewDialog({
    super.key,
    required this.name,
    required this.url,
    this.cacheKey,
    this.imageBytes,
  });

  final String name;
  final String url;
  final String? cacheKey;
  final Uint8List? imageBytes;

  static Future<void> show(
    BuildContext context, {
    required String name,
    required String url,
    String? cacheKey,
    Uint8List? imageBytes,
  }) {
    return showDialog<void>(
      context: context,
      builder: (context) => CaseAttachedFilePreviewDialog(
        name: name,
        url: url,
        cacheKey: cacheKey,
        imageBytes: imageBytes,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vcare = context.vcare;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: VCareRadius.xlAll),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(
                    LucideIcons.x,
                    size: 18,
                    color: vcare.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: vcare.border),
          Flexible(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.75,
              ),
              child: Container(
                color: vcare.muted.withValues(alpha: 0.4),
                alignment: Alignment.center,
                child: InteractiveViewer(
                  child: imageBytes != null
                      ? Image.memory(
                          imageBytes!,
                          fit: BoxFit.contain,
                          gaplessPlayback: true,
                          errorBuilder: (_, _, _) =>
                              const Icon(LucideIcons.imageOff, size: 32),
                        )
                      : VCareCachedImage(
                          imageUrl: url,
                          cacheKey: cacheKey,
                          fit: BoxFit.contain,
                          showLoadingIndicator: true,
                          fadeInDuration: Duration.zero,
                          errorWidget:
                              const Icon(LucideIcons.imageOff, size: 32),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}