import 'package:dio/dio.dart';

import 'package:vcare_admin/core/config/api_endpoints.dart';
import 'package:vcare_admin/core/services/network/api_client.dart';
import 'package:vcare_admin/core/services/network/http_response_validator.dart';
import 'package:vcare_admin/core/services/network/models/request_body.dart';
import 'package:vcare_admin/core/services/network/typedefs/response_or_exception.dart';
import 'package:vcare_admin/features/account_setup/data/mappers/account_setup_mapper.dart';
import 'package:vcare_admin/features/account_setup/data/models/account_setup_model.dart';
import 'package:vcare_admin/features/account_setup/domain/entities/account_setup.dart';
import 'package:vcare_admin/features/account_setup/domain/repositories/account_setup_repository.dart';
import 'package:vcare_admin/features/auth/data/auth_api_headers.dart';

class AccountSetupRepositoryImpl implements AccountSetupRepository {
  const AccountSetupRepositoryImpl(this.apiClient);

  final ApiClient apiClient;

  @override
  Future<EitherResponseOrException<AccountSetup>> acceptInvitation({
    required String token,
    required String password,
    CancelToken? cancelToken,
  }) {
    return safeNetworkCall(() async {
      final response = await apiClient.post(
        ApiEndpoints.usersAcceptInvitation,
        JsonRequestBody({'token': token, 'password': password}),
        cancelToken: cancelToken,
        isAuthenticated: false,
        additionalHeaders: AuthApiHeaders.admin,
      );

      final model = ResponseValidator.parse(
        response,
        (data) {
          if (data is Map<String, dynamic>) {
            return AccountSetupModel.fromJson(data);
          }
          return const AccountSetupModel();
        },
        dataValidator: (data) => data == null || data is Map,
      );

      return model.toEntity();
    });
  }
}
