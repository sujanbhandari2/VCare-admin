import 'package:vcare_admin/core/config/env/env.dart';
import 'package:vcare_admin/core/config/env/env_keys.dart';
import 'package:vcare_admin/core/config/flavor/configuration.dart';
import 'package:vcare_admin/core/config/flavor/flavor.dart';

class ProductionConfiguration extends Configuration {
  /// Private internal constructor
  ///
  ProductionConfiguration._internal()
    : super(
        maxCacheAge: const Duration(days: 45),
        dioCacheForceRefreshKey: 'dio_cache_force_refresh_key',
        hiveBoxName: Env.instance.valueOf(EnvKeys.storageBoxName) ?? '',
        baseUrl: Env.instance.valueOf(EnvKeys.baseUrl) ?? '',
      );

  /// Singleton instance of this class
  ///
  static final ProductionConfiguration instance = ._internal();

  @override
  Flavor get flavor => Flavor.prod;

  @override
  String get apiBaseUrl => apiBaseUrlV1;

  @override
  List<String> get defaultAdminPortalLinkHosts => const [
    'admin.vitafyhealth.com',
    'admin.vcareadvocacy.com',
  ];
}
