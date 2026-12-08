import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:vcare_admin/app/router/app_router.dart';
import 'package:vcare_admin/core/config/flavor/configuration_provider.dart';
import 'package:vcare_admin/core/deep_linking/app_deep_link_intent.dart';
import 'package:vcare_admin/core/deep_linking/app_deep_link_parser.dart';
import 'package:vcare_admin/core/deep_linking/app_deep_link_uri.dart';
import 'package:vcare_admin/core/deep_linking/tagged_note_context_repository.dart';
import 'package:vcare_admin/core/deep_linking/tagged_note_deep_link_email_mask.dart';
import 'package:vcare_admin/core/deep_linking/tagged_note_email_token_payload.dart';
import 'package:vcare_admin/core/services/network/api_client_provider.dart';
import 'package:vcare_admin/core/services/storage/storage_keys.dart';
import 'package:vcare_admin/core/services/storage/storage_service_provider.dart';
import 'package:vcare_admin/features/auth/presentation/providers/admin_auth_session_provider.dart';
import 'package:vcare_admin/features/auth/presentation/providers/user_logged_in_state_provider.dart';
import 'package:vcare_admin/features/cases/presentation/providers/case_repository_provider.dart';
import 'package:vcare_admin/features/auth/presentation/providers/auth_repository_provider.dart';
import 'package:vcare_admin/features/cases/presentation/widgets/case_tagged_note_account_mismatch_dialog.dart';
import 'package:vcare_admin/shared/session/user_session_cleanup.dart';
import 'package:vcare_admin/shared/utils/extension_functions.dart';
import 'package:vcare_admin/shared/utils/network_error_message.dart';
import 'package:vcare_admin/shared/widgets/vcare_toast.dart';

part 'app_deep_link_coordinator.g.dart';

class AppDeepLinkCoordinatorState {
  const AppDeepLinkCoordinatorState({
    this.pending,
    this.isHandling = false,
    this.listening = false,
  });

  final AppDeepLinkIntent? pending;
  final bool isHandling;
  final bool listening;

  AppDeepLinkCoordinatorState copyWith({
    AppDeepLinkIntent? pending,
    bool clearPending = false,
    bool? isHandling,
    bool? listening,
  }) {
    return AppDeepLinkCoordinatorState(
      pending: clearPending ? null : pending ?? this.pending,
      isHandling: isHandling ?? this.isHandling,
      listening: listening ?? this.listening,
    );
  }
}

@Riverpod(keepAlive: true)
TaggedNoteContextRepository taggedNoteContextRepository(Ref ref) {
  return TaggedNoteContextRepository(ref.watch(apiClientProvider));
}

@Riverpod(keepAlive: true)
class AppDeepLinkCoordinator extends _$AppDeepLinkCoordinator {
  AppLinks? _appLinks;
  StreamSubscription<Uri>? _subscription;
  bool _started = false;

  @override
  AppDeepLinkCoordinatorState build() {
    ref.onDispose(() {
      unawaited(_subscription?.cancel());
      _subscription = null;
      _started = false;
    });
    return const AppDeepLinkCoordinatorState();
  }

  /// Starts listening for platform deep links (idempotent).
  Future<void> startListening() async {
    if (_started) return;
    _started = true;
    state = state.copyWith(listening: true);

    _appLinks = AppLinks();
    try {
      // Cold-start links are stashed only — splash/login consumes after the
      // shell is ready so home navigation cannot overwrite the destination.
      final initial = await _appLinks!.getInitialLink();
      if (initial != null) {
        stashUriIfDeepLink(initial);
      }
    } catch (_) {}

    _subscription = _appLinks!.uriLinkStream.listen(
      (uri) {
        unawaited(handleUri(uri));
      },
      onError: (_) {},
    );
  }

  /// Stores [uri] as pending when not logged in (used by GoRouter redirect).
  void stashUriIfDeepLink(Uri uri) {
    final intent = _parseAllowed(uri);
    if (intent == null) return;
    state = state.copyWith(pending: intent);
  }

  Future<void> handleUri(Uri uri) async {
    final intent = _parseAllowed(uri);
    if (intent == null) return;
    await handleIntent(intent);
  }

  Future<void> handleIntent(AppDeepLinkIntent intent) async {
    // Invitation activation works without a session, so skip the login gate.
    if (intent is AccountSetupDeepLink) {
      await _execute(intent);
      return;
    }

    final loggedIn = ref.read(userLoggedInStateProvider);
    if (!loggedIn) {
      state = state.copyWith(pending: intent);
      final context = AppRouter.rootNavigatorKey.currentContext;
      if (context != null && context.mounted) {
        context.go(AppRouter.login);
      }
      return;
    }

    await _execute(intent);
  }

  /// Consumes a pending deep link after splash or successful login.
  Future<void> consumePendingAfterAuth() async {
    final pending = state.pending;
    if (pending == null) return;
    if (!ref.read(userLoggedInStateProvider)) return;
    state = state.copyWith(clearPending: true);
    await _execute(pending);
  }

  /// Opens a pending account-setup link (cold start) regardless of auth state.
  ///
  /// Returns `true` when a link was consumed, so the splash screen can skip
  /// its default home/login navigation.
  Future<bool> consumePendingAccountSetup() async {
    final pending = state.pending;
    if (pending is! AccountSetupDeepLink) return false;
    state = state.copyWith(clearPending: true);
    await _execute(pending);
    return true;
  }

  AppDeepLinkIntent? _parseAllowed(Uri uri) {
    final hosts = ref.read(flavorConfigurationProvider).adminPortalLinkHosts;
    if (!AppDeepLinkUri.isAllowedAdminPortalUri(uri, hosts)) {
      return null;
    }
    return AppDeepLinkParser.parse(uri);
  }

  Future<void> _execute(AppDeepLinkIntent intent) async {
    if (state.isHandling) {
      state = state.copyWith(pending: intent);
      return;
    }

    state = state.copyWith(isHandling: true, clearPending: true);
    try {
      switch (intent) {
        case CaseAssigneeDeepLink(:final caseId):
          await _openCaseAssignee(caseId);
        case TaggedNoteDeepLink(:final token):
          await _openTaggedNote(token);
        case AccountSetupDeepLink():
          _openAccountSetup(intent);
      }
    } finally {
      if (ref.mounted) {
        state = state.copyWith(isHandling: false);
      }
    }
  }

  void _openAccountSetup(AccountSetupDeepLink link) {
    final context = AppRouter.rootNavigatorKey.currentContext;
    if (context == null || !context.mounted) return;

    context.goNamed(
      AppRouter.accountSetupName,
      queryParameters: {
        'token': link.token,
        if (link.email != null) 'email': link.email!,
        if (link.fullName != null) 'fullName': link.fullName!,
        if (link.tenantName != null) 'tenantName': link.tenantName!,
      },
    );
  }

  Future<void> _openCaseAssignee(String caseId) async {
    final response = await ref
        .read(caseRepositoryProvider)
        .fetchCaseDetail(caseId, forceRefresh: true);

    final context = AppRouter.rootNavigatorKey.currentContext;
    if (context == null || !context.mounted) return;

    response.when(
      failure: (_) {
        context.go(AppRouter.cases);
        context.showVcareToast(
          title: 'Case not found',
          variant: VcareToastVariant.destructive,
        );
      },
      success: (_) {
        context.goNamed(
          AppRouter.caseDetailName,
          pathParameters: {'id': caseId},
        );
      },
    );
  }

  Future<void> _openTaggedNote(String token) async {
    final contextResponse = await ref
        .read(taggedNoteContextRepositoryProvider)
        .fetchContext(token: token);

    final context = AppRouter.rootNavigatorKey.currentContext;
    if (context == null || !context.mounted) return;

    final apiContext = contextResponse.when(
      failure: (error) {
        context.showVcareToast(
          title: error.userMessage.isNotEmpty
              ? error.userMessage
              : 'This link is invalid or has expired.',
          variant: VcareToastVariant.destructive,
        );
        return null;
      },
      success: (data) => data,
    );
    if (apiContext == null) return;

    final payload = TaggedNoteEmailTokenPayload.tryDecode(token);
    final caseId = apiContext.caseId.isNotEmpty
        ? apiContext.caseId
        : (payload?.caseId ?? '');
    final entryNoteId = apiContext.entryNoteId.isNotEmpty
        ? apiContext.entryNoteId
        : (payload?.entryNoteId ?? '');
    final taggedEmail = payload?.taggedEmail.trim() ?? '';

    if (caseId.isEmpty) {
      context.showVcareToast(
        title: 'This link is invalid or has expired.',
        variant: VcareToastVariant.destructive,
      );
      return;
    }

    final sessionEmail = _currentUserEmail();
    if (taggedEmail.isNotEmpty &&
        sessionEmail.isNotEmpty &&
        sessionEmail.toLowerCase() != taggedEmail.toLowerCase()) {
      final masked = maskTaggedNoteEmail(taggedEmail);
      await CaseTaggedNoteAccountMismatchDialog.show(
        context,
        maskedEmail: masked,
        onSignOut: () {
          unawaited(
            _signOutPreservingPending(TaggedNoteDeepLink(token: token)),
          );
        },
      );
      return;
    }

    // Optional tenant sanity check when both sides are known.
    final sessionTenant = ref
        .read(storageServiceProvider)
        .get(StorageKeys.loggedInUserTenantId)
        ?.toString()
        .trim();
    final tokenTenant = payload?.tenantId.trim() ?? '';
    if (sessionTenant != null &&
        sessionTenant.isNotEmpty &&
        tokenTenant.isNotEmpty &&
        sessionTenant != tokenTenant) {
      final masked = maskTaggedNoteEmail(
        taggedEmail.isNotEmpty ? taggedEmail : apiContext.maskedEmail,
      );
      await CaseTaggedNoteAccountMismatchDialog.show(
        context,
        maskedEmail: masked.isEmpty ? '****@****' : masked,
        onSignOut: () {
          unawaited(
            _signOutPreservingPending(TaggedNoteDeepLink(token: token)),
          );
        },
      );
      return;
    }

    context.goNamed(
      AppRouter.caseDetailName,
      pathParameters: {'id': caseId},
      queryParameters: {
        if (entryNoteId.isNotEmpty) 'highlightNoteId': entryNoteId,
        'fromDeepLink': '1',
      },
    );
  }

  String _currentUserEmail() {
    final sessionEmail =
        ref.read(adminAuthSessionProvider).user?.email.trim() ?? '';
    if (sessionEmail.isNotEmpty) return sessionEmail;
    return ref
            .read(storageServiceProvider)
            .get(StorageKeys.loggedInUserEmail)
            ?.toString()
            .trim() ??
        '';
  }

  Future<void> _signOutPreservingPending(AppDeepLinkIntent pending) async {
    state = state.copyWith(pending: pending);

    final storage = ref.read(storageServiceProvider);
    final apiBaseUrl = ref.read(flavorConfigurationProvider).apiBaseUrl;
    final authRepository = ref.read(authRepositoryProvider);

    unawaited(
      logoutSessionBestEffort(
        storage: storage,
        authRepository: authRepository,
      ),
    );

    await clearUserSessionStorage(storage: storage, apiBaseUrl: apiBaseUrl);
    await ref.read(adminAuthSessionProvider.notifier).clearSession();
    final container = _tryContainer();
    if (container != null) {
      invalidateUserScopedProviders(container: container);
    }
    ref.invalidate(userLoggedInStateProvider);
    AppRouter.refreshNotifier.refresh();

    try {
      AppRouter.rootNavigatorKey.currentContext?.goNamed(
        AppRouter.login.toPathName,
      );
    } catch (_) {}
  }

  ProviderContainer? _tryContainer() {
    final context = AppRouter.rootNavigatorKey.currentContext;
    if (context == null) return null;
    try {
      return ProviderScope.containerOf(context);
    } catch (_) {
      return null;
    }
  }
}
