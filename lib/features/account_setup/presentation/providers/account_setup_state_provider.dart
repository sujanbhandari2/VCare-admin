import 'dart:async';

import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:vcare_admin/features/account_setup/presentation/providers/account_setup_repository_provider.dart';
import 'package:vcare_admin/features/account_setup/presentation/state/account_setup_state.dart';
import 'package:vcare_admin/shared/utils/network_error_message.dart';

part 'account_setup_state_provider.g.dart';

@Riverpod(keepAlive: true)
class AccountSetupStateNotifier extends _$AccountSetupStateNotifier {
  Completer<void>? _requestCompleter;

  @override
  AccountSetupState build() => const AccountSetupState();

  Future<void> acceptInvitation({
    required String token,
    required String password,
    CancelToken? cancelToken,
    void Function(bool success)? onCompleted,
  }) async {
    if (_requestCompleter != null && !_requestCompleter!.isCompleted) {
      onCompleted?.call(false);
      return;
    }

    _requestCompleter = Completer<void>();

    if (ref.mounted) {
      state = state.loading();
    }

    final response = await ref
        .read(accountSetupRepositoryProvider)
        .acceptInvitation(
          token: token,
          password: password,
          cancelToken: cancelToken,
        );

    response.when(
      failure: (error) {
        if (ref.mounted) {
          state = state.failure(error.userMessage);
        }
        onCompleted?.call(false);
      },
      success: (result) {
        if (ref.mounted) {
          state = state.success(result);
        }
        onCompleted?.call(true);
      },
    );

    _requestCompleter?.complete();
  }

  /// Clears the previous outcome (e.g. when a new invitation link opens).
  void reset() {
    if (ref.mounted) {
      state = const AccountSetupState();
    }
  }
}
