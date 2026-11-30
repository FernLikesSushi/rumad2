// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_sync.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Syncs class profiles while listened to, and reports what the user should
/// know. Emits nothing when no sync service is available.

@ProviderFor(profileSync)
final profileSyncProvider = ProfileSyncProvider._();

/// Syncs class profiles while listened to, and reports what the user should
/// know. Emits nothing when no sync service is available.

final class ProfileSyncProvider
    extends
        $FunctionalProvider<
          AsyncValue<SyncNotice>,
          SyncNotice,
          Stream<SyncNotice>
        >
    with $FutureModifier<SyncNotice>, $StreamProvider<SyncNotice> {
  /// Syncs class profiles while listened to, and reports what the user should
  /// know. Emits nothing when no sync service is available.
  ProfileSyncProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'profileSyncProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$profileSyncHash();

  @$internal
  @override
  $StreamProviderElement<SyncNotice> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<SyncNotice> create(Ref ref) {
    return profileSync(ref);
  }
}

String _$profileSyncHash() => r'90438547a9518314c14579794bc467451e0dae09';
