import 'package:dio/dio.dart';

import 'package:vcare_admin/core/services/network/typedefs/response_or_exception.dart';
import 'package:vcare_admin/features/account_setup/domain/entities/account_setup.dart';

abstract class AccountSetupRepository {
  /// Activates an invited account with a password (`POST users/invitations/accept`).
  Future<EitherResponseOrException<AccountSetup>> acceptInvitation({
    required String token,
    required String password,
    CancelToken? cancelToken,
  });
}
