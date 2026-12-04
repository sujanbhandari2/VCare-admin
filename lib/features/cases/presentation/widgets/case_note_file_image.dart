import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import 'package:vcare_admin/core/styles/vcare_theme.dart';
import 'package:vcare_admin/features/cases/domain/entities/case_attached_file.dart';
import 'package:vcare_admin/features/cases/utils/case_attached_file_actions.dart';
import 'package:vcare_admin/features/cases/utils/case_note_file_utils.dart';
import 'package:vcare_admin/shared/widgets/vcare_cached_image.dart';

/// Thumbnail or full-size image for a case note attachment.
///
/// Uses [CaseNoteFile.networkPreviewUrl] when present; otherwise fetches bytes
/// from the authenticated file content endpoint (matches web `viewFileContent`).
class CaseNoteFileImage extends ConsumerStatefulWidget {
  const CaseNoteFileImage({
    super.key,
    required this.file,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.showLoadingIndicator = false,
  });

  final CaseAttachedFileLike file;
  final double? width;
  final double? height;
  final BoxFit fit;
  final bool showLoadingIndicator;

  static Future<Uint8List?> loadAuthenticatedBytes(
    WidgetRef ref,
    CaseAttachedFileLike file,
  ) async {
    if (!file.prefersAuthenticatedImageLoad) return null;
    return fetchCaseAttachedFileBytes(ref, file, download: false);
  }

  @override
  ConsumerState<CaseNoteFileImage> createState() => _CaseNoteFileImageState();
}

class _CaseNoteFileImageState extends ConsumerState<CaseNoteFileImage> {
  Uint8List? _bytes;
  bool _failed = false;
  bool _fetching = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _fetchIfNeeded());
  }

  @override
  void didUpdateWidget(covariant CaseNoteFileImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.file.id != widget.file.id ||
        oldWidget.file.previewLink != widget.file.previewLink) {
      _bytes = null;
      _failed = false;
      _fetching = false;
      WidgetsBinding.instance.addPostFrameCallback((_) => _fetchIfNeeded());
    }
  }

  Future<void> _fetchIfNeeded() async {
    if (!mounted ||
        _fetching ||
        _bytes != null ||
        !widget.file.prefersAuthenticatedImageLoad) {
      return;
    }

    _fetching = true;
    final bytes = await CaseNoteFileImage.loadAuthenticatedBytes(
      ref,
      widget.file,
    );
    if (!mounted) return;

    setState(() {
      _fetching = false;
      if (bytes == null) {
        _failed = true;
      } else {
        _bytes = bytes;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final vcare = context.vcare;
    final preview = widget.file.networkPreviewUrl;

    if (preview != null) {
      return VCareCachedImage(
        imageUrl: preview,
        cacheKey: 'case-note-file:${widget.file.id}',
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
        showLoadingIndicator: widget.showLoadingIndicator,
        fadeInDuration: Duration.zero,
        errorWidget: _errorPlaceholder(vcare),
      );
    }

    if (_bytes != null) {
      return Image.memory(
        _bytes!,
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => _errorPlaceholder(vcare),
      );
    }

    if (_failed) {
      return _errorPlaceholder(vcare);
    }

    if (_fetching || widget.showLoadingIndicator) {
      return SizedBox(
        width: widget.width,
        height: widget.height,
        child: Center(
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: vcare.primary,
          ),
        ),
      );
    }

    final fallback = widget.file.viewUrl.trim();
    if (fallback.isEmpty) {
      return _errorPlaceholder(vcare);
    }

    return VCareCachedImage(
      imageUrl: fallback,
      cacheKey: 'case-note-file:${widget.file.id}',
      width: widget.width,
      height: widget.height,
      fit: widget.fit,
      fadeInDuration: Duration.zero,
      errorWidget: _errorPlaceholder(vcare),
    );
  }

  Widget _errorPlaceholder(VCareThemeExtension vcare) {
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: ColoredBox(
        color: vcare.muted,
        child: Icon(
          LucideIcons.image,
          size: 18,
          color: vcare.mutedForeground,
        ),
      ),
    );
  }
}