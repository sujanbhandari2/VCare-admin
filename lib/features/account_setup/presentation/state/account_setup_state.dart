import 'package:vcare_admin/features/account_setup/domain/entities/account_setup.dart';
import 'package:vcare_admin/shared/state/operation_state.dart';

class AccountSetupState {
  const AccountSetupState({
    this.operation = const OperationState<AccountSetup>.idle(),
  });

  final OperationState<AccountSetup> operation;

  bool get submitting => operation.isLoading;
  bool get hasError => operation.hasError;
  String? get error => operation.errorMessage;

  AccountSetupState loading() =>
      const AccountSetupState(operation: OperationState<AccountSetup>.loading());

  AccountSetupState success(AccountSetup data) =>
      AccountSetupState(operation: OperationState.success(data));

  AccountSetupState failure(String? message) =>
      AccountSetupState(operation: OperationState.failure(message));
}
