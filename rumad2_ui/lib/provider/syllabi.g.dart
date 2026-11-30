// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'syllabi.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(syllabi)
final syllabiProvider = SyllabiProvider._();

final class SyllabiProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, String>>,
          Map<String, String>,
          FutureOr<Map<String, String>>
        >
    with
        $FutureModifier<Map<String, String>>,
        $FutureProvider<Map<String, String>> {
  SyllabiProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syllabiProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$syllabiHash();

  @$internal
  @override
  $FutureProviderElement<Map<String, String>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Map<String, String>> create(Ref ref) {
    return syllabi(ref);
  }
}

String _$syllabiHash() => r'197d0ca71151040b8b431b598ad6835cf7da9125';
