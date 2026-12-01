// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'router.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The app's router. Lives in a provider so [GoRouter.redirect] can read
/// session state through [ref]; a [ChangeNotifier] bound to
/// [rumadSessionProvider] re-runs the redirect whenever the session comes
/// and goes.

@ProviderFor(router)
final routerProvider = RouterProvider._();

/// The app's router. Lives in a provider so [GoRouter.redirect] can read
/// session state through [ref]; a [ChangeNotifier] bound to
/// [rumadSessionProvider] re-runs the redirect whenever the session comes
/// and goes.

final class RouterProvider
    extends $FunctionalProvider<GoRouter, GoRouter, GoRouter>
    with $Provider<GoRouter> {
  /// The app's router. Lives in a provider so [GoRouter.redirect] can read
  /// session state through [ref]; a [ChangeNotifier] bound to
  /// [rumadSessionProvider] re-runs the redirect whenever the session comes
  /// and goes.
  RouterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'routerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$routerHash();

  @$internal
  @override
  $ProviderElement<GoRouter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GoRouter create(Ref ref) {
    return router(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoRouter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoRouter>(value),
    );
  }
}

String _$routerHash() => r'2b4b52bf33bcbdffee3f1492d0b789b22749cfc3';
