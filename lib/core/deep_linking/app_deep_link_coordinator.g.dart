// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_deep_link_coordinator.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(taggedNoteContextRepository)
final taggedNoteContextRepositoryProvider =
    TaggedNoteContextRepositoryProvider._();

final class TaggedNoteContextRepositoryProvider
    extends
        $FunctionalProvider<
          TaggedNoteContextRepository,
          TaggedNoteContextRepository,
          TaggedNoteContextRepository
        >
    with $Provider<TaggedNoteContextRepository> {
  TaggedNoteContextRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'taggedNoteContextRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$taggedNoteContextRepositoryHash();

  @$internal
  @override
  $ProviderElement<TaggedNoteContextRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  TaggedNoteContextRepository create(Ref ref) {
    return taggedNoteContextRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TaggedNoteContextRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TaggedNoteContextRepository>(value),
    );
  }
}

String _$taggedNoteContextRepositoryHash() =>
    r'2672ecca25510fc0bc921f062fdc387be2bf8d00';

@ProviderFor(AppDeepLinkCoordinator)
final appDeepLinkCoordinatorProvider = AppDeepLinkCoordinatorProvider._();

final class AppDeepLinkCoordinatorProvider
    extends
        $NotifierProvider<AppDeepLinkCoordinator, AppDeepLinkCoordinatorState> {
  AppDeepLinkCoordinatorProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appDeepLinkCoordinatorProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appDeepLinkCoordinatorHash();

  @$internal
  @override
  AppDeepLinkCoordinator create() => AppDeepLinkCoordinator();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppDeepLinkCoordinatorState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppDeepLinkCoordinatorState>(value),
    );
  }
}

String _$appDeepLinkCoordinatorHash() =>
    r'aa33946ef153cf487967e27125c528423f8a9bf1';

abstract class _$AppDeepLinkCoordinator
    extends $Notifier<AppDeepLinkCoordinatorState> {
  AppDeepLinkCoordinatorState build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref =
        this.ref
            as $Ref<AppDeepLinkCoordinatorState, AppDeepLinkCoordinatorState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AppDeepLinkCoordinatorState,
                AppDeepLinkCoordinatorState
              >,
              AppDeepLinkCoordinatorState,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
