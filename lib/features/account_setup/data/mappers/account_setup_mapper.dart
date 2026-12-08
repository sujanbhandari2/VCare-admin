import 'package:vcare_admin/features/account_setup/data/models/account_setup_model.dart';
import 'package:vcare_admin/features/account_setup/domain/entities/account_setup.dart';

extension AccountSetupModelMapper on AccountSetupModel {
  AccountSetup toEntity() => AccountSetup(message: message);
}

extension AccountSetupEntityMapper on AccountSetup {
  AccountSetupModel toModel() => AccountSetupModel(message: message);
}
