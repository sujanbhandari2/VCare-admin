import 'package:vcare_admin/core/config/env/env.dart';
import 'package:vcare_admin/core/config/env/env_keys.dart';
import 'package:vcare_admin/core/config/flavor/configuration.dart';
import 'package:vcare_admin/core/config/flavor/flavor.dart';

class UatConfiguration extends Configuration {
  /// Private internal constructor
  ///
  UatConfiguration._internal()
    : super(
        maxCacheAge: const Duration(days: 45),
        dioCacheForceRefreshKey: 'dio_cache_force_refresh_key_uat',
        hiveBoxName: Env.instance.valueOf(EnvKeys.storageBoxName) ?? '',
        baseUrl: Env.instance.valueOf(EnvKeys.baseUrl) ?? '',
      );

  /// Singleton instance of this class
  ///
  static final UatConfiguration instance = UatConfiguration._internal();

  @override
  Flavor get flavor => Flavor.uat;

  @override
  String get apiBaseUrl => apiBaseUrlV1;

  @override
  List<String> get defaultAdminPortalLinkHosts => const [
    'uat-admin.vitafyhealth.com',
    'uat-admin.vcareadvocacy.com',
  ];
}
