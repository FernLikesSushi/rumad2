// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ssh_password.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// SSH password, kept in memory only (never persisted, like the Solid app).

@ProviderFor(SshPassword)
final sshPasswordProvider = SshPasswordProvider._();

/// SSH password, kept in memory only (never persisted, like the Solid app).
final class SshPasswordProvider extends $NotifierProvider<SshPassword, String> {
  /// SSH password, kept in memory only (never persisted, like the Solid app).
  SshPasswordProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sshPasswordProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sshPasswordHash();

  @$internal
  @override
  SshPassword create() => SshPassword();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$sshPasswordHash() => r'57466b02d9440691b1432e78c0e8fb3ec38b7003';

/// SSH password, kept in memory only (never persisted, like the Solid app).

abstract class _$SshPassword extends $Notifier<String> {
  String build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String, String>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String, String>,
              String,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
