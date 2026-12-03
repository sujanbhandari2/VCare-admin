import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vcare_admin/core/deep_linking/app_deep_link_coordinator.dart';
import 'package:vcare_admin/core/deep_linking/app_deep_link_intent.dart';

/// Route target for `/tagged-notes?token=...` while the coordinator resolves.
class TaggedNotesDeepLinkScreen extends ConsumerStatefulWidget {
  const TaggedNotesDeepLinkScreen({super.key, required this.token});

  final String token;

  @override
  ConsumerState<TaggedNotesDeepLinkScreen> createState() =>
      _TaggedNotesDeepLinkScreenState();
}

class _TaggedNotesDeepLinkScreenState
    extends ConsumerState<TaggedNotesDeepLinkScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final token = widget.token.trim();
      if (token.isEmpty) return;
      ref
          .read(appDeepLinkCoordinatorProvider.notifier)
          .handleIntent(TaggedNoteDeepLink(token: token));
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
