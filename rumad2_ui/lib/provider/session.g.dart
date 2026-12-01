// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The live SSH session, or null when disconnected. Connects lazily, on the
/// first action that needs it. Owns the single [RumadSession.screens]
/// subscription so a backend disconnect clears the session regardless of
/// whether anyone is watching [rumadScreensProvider].

@ProviderFor(RumadSessionNotifier)
final rumadSessionProvider = RumadSessionNotifierProvider._();

/// The live SSH session, or null when disconnected. Connects lazily, on the
/// first action that needs it. Owns the single [RumadSession.screens]
/// subscription so a backend disconnect clears the session regardless of
/// whether anyone is watching [rumadScreensProvider].
final class RumadSessionNotifierProvider
    extends $NotifierProvider<RumadSessionNotifier, RumadSession?> {
  /// The live SSH session, or null when disconnected. Connects lazily, on the
  /// first action that needs it. Owns the single [RumadSession.screens]
  /// subscription so a backend disconnect clears the session regardless of
  /// whether anyone is watching [rumadScreensProvider].
  RumadSessionNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'rumadSessionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$rumadSessionNotifierHash();

  @$internal
  @override
  RumadSessionNotifier create() => RumadSessionNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RumadSession? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RumadSession?>(value),
    );
  }
}

String _$rumadSessionNotifierHash() =>
    r'3d7e7f559ae6a9a2f18329d1b0a67235460a8005';

/// The live SSH session, or null when disconnected. Connects lazily, on the
/// first action that needs it. Owns the single [RumadSession.screens]
/// subscription so a backend disconnect clears the session regardless of
/// whether anyone is watching [rumadScreensProvider].

abstract class _$RumadSessionNotifier extends $Notifier<RumadSession?> {
  RumadSession? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<RumadSession?, RumadSession?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<RumadSession?, RumadSession?>,
              RumadSession?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Every screen the backend sends, for the current [rumadSessionProvider].
/// The session notifier owns the actual subscription; this provider just
/// exposes its broadcast stream to the UI.

@ProviderFor(rumadScreens)
final rumadScreensProvider = RumadScreensProvider._();

/// Every screen the backend sends, for the current [rumadSessionProvider].
/// The session notifier owns the actual subscription; this provider just
/// exposes its broadcast stream to the UI.

final class RumadScreensProvider
    extends
        $FunctionalProvider<
          AsyncValue<ClassifiedScreen>,
          ClassifiedScreen,
          Stream<ClassifiedScreen>
        >
    with $FutureModifier<ClassifiedScreen>, $StreamProvider<ClassifiedScreen> {
  /// Every screen the backend sends, for the current [rumadSessionProvider].
  /// The session notifier owns the actual subscription; this provider just
  /// exposes its broadcast stream to the UI.
  RumadScreensProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'rumadScreensProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$rumadScreensHash();

  @$internal
  @override
  $StreamProviderElement<ClassifiedScreen> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<ClassifiedScreen> create(Ref ref) {
    return rumadScreens(ref);
  }
}

String _$rumadScreensHash() => r'd0e808bedbea044efd91e0cd3fa9ad936a08b7ac';

/// True once the backend ends a session on its own — a dropped connection
/// or a remote logout — as opposed to the user logging out, which never
/// raises it. Kept raised until the connection-lost dialog acknowledges
/// it, so repeated drops don't stack dialogs.

@ProviderFor(ConnectionLostNotifier)
final connectionLostProvider = ConnectionLostNotifierProvider._();

/// True once the backend ends a session on its own — a dropped connection
/// or a remote logout — as opposed to the user logging out, which never
/// raises it. Kept raised until the connection-lost dialog acknowledges
/// it, so repeated drops don't stack dialogs.
final class ConnectionLostNotifierProvider
    extends $NotifierProvider<ConnectionLostNotifier, bool> {
  /// True once the backend ends a session on its own — a dropped connection
  /// or a remote logout — as opposed to the user logging out, which never
  /// raises it. Kept raised until the connection-lost dialog acknowledges
  /// it, so repeated drops don't stack dialogs.
  ConnectionLostNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'connectionLostProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$connectionLostNotifierHash();

  @$internal
  @override
  ConnectionLostNotifier create() => ConnectionLostNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$connectionLostNotifierHash() =>
    r'1204d57fdf390c38c6275ee341bc38a6747f2f76';

/// True once the backend ends a session on its own — a dropped connection
/// or a remote logout — as opposed to the user logging out, which never
/// raises it. Kept raised until the connection-lost dialog acknowledges
/// it, so repeated drops don't stack dialogs.

abstract class _$ConnectionLostNotifier extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// True while any session action is pending — used to disable controls and
/// show a spinner. Tracks a counter so nested calls stay busy until the
/// outermost one finishes.

@ProviderFor(RumadBusyNotifier)
final rumadBusyProvider = RumadBusyNotifierProvider._();

/// True while any session action is pending — used to disable controls and
/// show a spinner. Tracks a counter so nested calls stay busy until the
/// outermost one finishes.
final class RumadBusyNotifierProvider
    extends $NotifierProvider<RumadBusyNotifier, bool> {
  /// True while any session action is pending — used to disable controls and
  /// show a spinner. Tracks a counter so nested calls stay busy until the
  /// outermost one finishes.
  RumadBusyNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'rumadBusyProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$rumadBusyNotifierHash();

  @$internal
  @override
  RumadBusyNotifier create() => RumadBusyNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$rumadBusyNotifierHash() => r'a4d8c1d127f2db804ab1a7d56f319d9c07027cdc';

/// True while any session action is pending — used to disable controls and
/// show a spinner. Tracks a counter so nested calls stay busy until the
/// outermost one finishes.

abstract class _$RumadBusyNotifier extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
