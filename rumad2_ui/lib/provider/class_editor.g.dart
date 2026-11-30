// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'class_editor.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Saved class profiles, persisted on every change.

@ProviderFor(ClassEditor)
final classEditorProvider = ClassEditorProvider._();

/// Saved class profiles, persisted on every change.
final class ClassEditorProvider
    extends $NotifierProvider<ClassEditor, ClassEditorState> {
  /// Saved class profiles, persisted on every change.
  ClassEditorProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'classEditorProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$classEditorHash();

  @$internal
  @override
  ClassEditor create() => ClassEditor();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ClassEditorState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ClassEditorState>(value),
    );
  }
}

String _$classEditorHash() => r'41d06d5b0edbfdc20b4a7962a629665d478be3a8';

/// Saved class profiles, persisted on every change.

abstract class _$ClassEditor extends $Notifier<ClassEditorState> {
  ClassEditorState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ClassEditorState, ClassEditorState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ClassEditorState, ClassEditorState>,
              ClassEditorState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
