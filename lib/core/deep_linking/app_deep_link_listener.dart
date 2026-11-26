import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vcare_admin/core/deep_linking/app_deep_link_coordinator.dart';
import 'package:vcare_admin/features/auth/presentation/providers/user_logged_in_state_provider.dart';

/// Boots deep-link listening and consumes pending links after login.
class AppDeepLinkListener extends ConsumerStatefulWidget {
  const AppDeepLinkListener({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AppDeepLinkListener> createState() =>
      _AppDeepLinkListenerState();
}

class _AppDeepLinkListenerState extends ConsumerState<AppDeepLinkListener> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(appDeepLinkCoordinatorProvider.notifier).startListening();
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(userLoggedInStateProvider, (previous, next) {
      if (previous == true || next != true) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read(appDeepLinkCoordinatorProvider.notifier)
            .consumePendingAfterAuth();
      });
    });

    return widget.child;
  }
}
