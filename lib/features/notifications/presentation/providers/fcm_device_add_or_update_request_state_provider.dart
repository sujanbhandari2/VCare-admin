import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vcare_admin/shared/utils/network_error_message.dart';

import '../../../../core/services/storage/storage_keys.dart';
import '../../../../core/services/storage/storage_service_provider.dart';
import '../../../../shared/utils/logger.dart';
import '../state/fcm_device_add_or_update_request_state.dart';
import 'notification_repository_provider.dart';

part 'fcm_device_add_or_update_request_state_provider.g.dart';

/// FcmDeviceAddOrUpdateRequestStateNotifier
///
@Riverpod(keepAlive: true)
class FcmDeviceAddOrUpdateRequestStateNotifier
    extends _$FcmDeviceAddOrUpdateRequestStateNotifier {
  @override
  FcmDeviceAddOrUpdateRequestState build() =>
      const FcmDeviceAddOrUpdateRequestState();

  /// Registers or updates the device FCM token after checking backend status.
  Future<void> registerOrUpdateFcmDevice({
    required String token,
    CancelToken? cancelToken,
    void Function()? onSuccess,
    void Function(String?)? onError,
  }) async {
    if (kIsWeb) return;

    final trimmedToken = token.trim();
    if (trimmedToken.isEmpty) {
      Logger.logMessage('[FCM] Token empty. Skipping device registration.');
      onError?.call('[FCM] Token empty. Skipping device registration.');
      return;
    }

    final storageService = ref.read(storageServiceProvider);
    final accessToken =
        storageService.get(StorageKeys.loggedInUserToken)?.toString() ?? '';
    if (accessToken.trim().isEmpty) {
      Logger.logMessage(
        '[FCM] User not authenticated. Skipping device token register.',
      );
      onError?.call(
        '[FCM] User not authenticated. Skipping device token register.',
      );
      return;
    }

    state = state.loading();

    final payloads = <String, dynamic>{
      'fcmToken': trimmedToken,
      'fcmPlatform': Platform.isIOS ? 'IOS' : 'ANDROID',
    };

    final repository = ref.read(notificationRepositoryProvider);
    final checkResponse = await repository.checkFcmDeviceStatus(
      cancelToken: cancelToken,
    );

    await checkResponse.when(
      failure: (_) async {
        await _submitToken(
          trimmedToken: trimmedToken,
          useUpdate: false,
          payloads: payloads,
          cancelToken: cancelToken,
          onSuccess: onSuccess,
          onError: onError,
        );
      },
      success: (status) async {
        final tokenChanged = status.hasFcmToken &&
            status.fcmRegistrationToken != null &&
            status.fcmRegistrationToken != trimmedToken;

        await _submitToken(
          trimmedToken: trimmedToken,
          useUpdate: status.hasFcmToken || tokenChanged,
          payloads: payloads,
          cancelToken: cancelToken,
          onSuccess: onSuccess,
          onError: onError,
        );
      },
    );
  }

  Future<void> _submitToken({
    required String trimmedToken,
    required bool useUpdate,
    required Map<String, dynamic> payloads,
    CancelToken? cancelToken,
    void Function()? onSuccess,
    void Function(String?)? onError,
  }) async {
    final repository = ref.read(notificationRepositoryProvider);
    final response = useUpdate
        ? await repository.updateDeviceToken(
            payloads: payloads,
            cancelToken: cancelToken,
          )
        : await repository.registerDeviceToken(
            payloads: payloads,
            cancelToken: cancelToken,
          );

    response.when(
      failure: (error) {
        if (ref.mounted) {
          state = state.failure(error.userMessage);
        }
        onError?.call(error.userMessage);
      },
      success: (_) {
        if (!ref.mounted) return;

        final storageService = ref.read(storageServiceProvider);
        storageService.set(StorageKeys.lastSyncedFcmToken, trimmedToken);
        final userId = storageService.get(StorageKeys.loggedInUserId);
        if (userId != null) {
          storageService.set(StorageKeys.lastSyncedFcmUserId, userId);
        }

        state = state.successState();
        onSuccess?.call();
      },
    );
  }
}