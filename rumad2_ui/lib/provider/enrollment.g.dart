// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'enrollment.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(EnrollmentRunner)
final enrollmentRunnerProvider = EnrollmentRunnerProvider._();

final class EnrollmentRunnerProvider
    extends $NotifierProvider<EnrollmentRunner, EnrollmentState> {
  EnrollmentRunnerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'enrollmentRunnerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$enrollmentRunnerHash();

  @$internal
  @override
  EnrollmentRunner create() => EnrollmentRunner();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(EnrollmentState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<EnrollmentState>(value),
    );
  }
}

String _$enrollmentRunnerHash() => r'27c93dde8a08d19e2bcffef7a1f145e6652c8661';

abstract class _$EnrollmentRunner extends $Notifier<EnrollmentState> {
  EnrollmentState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<EnrollmentState, EnrollmentState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<EnrollmentState, EnrollmentState>,
              EnrollmentState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
