// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'credentials.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Student credentials for scripted runs. Kept in memory only, like the
/// SSH password and the Solid app's original credential signal.

@ProviderFor(StudentCredentials)
final studentCredentialsProvider = StudentCredentialsProvider._();

/// Student credentials for scripted runs. Kept in memory only, like the
/// SSH password and the Solid app's original credential signal.
final class StudentCredentialsProvider
    extends $NotifierProvider<StudentCredentials, Credentials?> {
  /// Student credentials for scripted runs. Kept in memory only, like the
  /// SSH password and the Solid app's original credential signal.
  StudentCredentialsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'studentCredentialsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$studentCredentialsHash();

  @$internal
  @override
  StudentCredentials create() => StudentCredentials();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Credentials? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Credentials?>(value),
    );
  }
}

String _$studentCredentialsHash() =>
    r'88b37ff5cf995634a7063dfc23f618071c7bf557';

/// Student credentials for scripted runs. Kept in memory only, like the
/// SSH password and the Solid app's original credential signal.

abstract class _$StudentCredentials extends $Notifier<Credentials?> {
  Credentials? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Credentials?, Credentials?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Credentials?, Credentials?>,
              Credentials?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
