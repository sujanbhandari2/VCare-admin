import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:vcare_admin/core/services/network/api_client_provider.dart';
import 'package:vcare_admin/features/account_setup/data/repositories/account_setup_repository_impl.dart';
import 'package:vcare_admin/features/account_setup/domain/repositories/account_setup_repository.dart';

part 'account_setup_repository_provider.g.dart';

@Riverpod(keepAlive: true)
AccountSetupRepository accountSetupRepository(Ref ref) {
  final apiClient = ref.watch(apiClientProvider);
  return AccountSetupRepositoryImpl(apiClient);
}
