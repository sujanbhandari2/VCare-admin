import 'package:vcare_admin/core/config/env/env.dart';
import 'package:vcare_admin/core/config/env/env_keys.dart';
import 'package:vcare_admin/core/config/flavor/configuration.dart';
import 'package:vcare_admin/core/config/flavor/flavor.dart';

class QaConfiguration extends Configuration {
  /// Private internal constructor
  ///
  QaConfiguration._internal()
    : super(
        maxCacheAge: const Duration(days: 45),
        dioCacheForceRefreshKey: 'dio_cache_force_refresh_key_qa',
        hiveBoxName: Env.instance.valueOf(EnvKeys.storageBoxName) ?? '',
        baseUrl: Env.instance.valueOf(EnvKeys.baseUrl) ?? '',
      );

  /// Singleton instance of this class
  ///
  static final QaConfiguration instance = QaConfiguration._internal();

  @override
  Flavor get flavor => Flavor.qa;

  @override
  String get apiBaseUrl => apiBaseUrlV1;

  @override
  List<String> get defaultAdminPortalLinkHosts => const [
    'qa-admin.vitafyhealth.com',
    'qa-admin.vcareadvocacy.com',
  ];
}
