import 'dart:convert';

import 'package:cloudkit_sync/cloudkit_sync.dart';
import 'package:flutter/foundation.dart';

import 'engine.dart';

/// iCloud via CloudKit (iOS 17+, macOS 14+): one record per profile in the
/// user's private database, synced by `CKSyncEngine` with push updates.
class CloudKitBackend implements SyncBackend {
  CloudKitBackend._();

  /// Null off iOS/macOS, on older versions, or without a configured
  /// container (see the plugin's `RumadCloudKitContainer`).
  static Future<SyncBackend?> create() async {
    if (kIsWeb) return null;
    final apple = switch (defaultTargetPlatform) {
      TargetPlatform.iOS || TargetPlatform.macOS => true,
      _ => false,
    };
    if (!apple || !await CloudKitSync.available()) return null;
    return CloudKitBackend._();
  }

  @override
  String get id => 'cloudkit';

  @override
  Future<Map<String, String>> list() => CloudKitSync.list();

  @override
  Future<void> put(String name, String json) =>
      CloudKitSync.put(recordName(name), name, json);

  @override
  Future<void> remove(String name) => CloudKitSync.remove(recordName(name));

  @override
  Stream<SyncEvent> get events => CloudKitSync.changes.map(
    (change) => switch (change) {
      CloudKitChanged() => const RemoteChanged(),
      CloudKitReset() => const RemoteReset(),
      CloudKitQuotaExceeded() => const RemoteQuotaExceeded(),
      CloudKitConflict(:final name) => RemoteConflict(name),
    },
  );

  /// The record name for a profile. Names can be any length and any
  /// characters, record names can't, so it's a hash: FNV-1a 128 of the UTF-8
  /// name, stable across devices.
  @visibleForTesting
  static String recordName(String name) {
    final mask = (BigInt.one << 128) - BigInt.one;
    final prime = BigInt.parse('0000000001000000000000000000013b', radix: 16);
    var hash = BigInt.parse('6c62272e07bb014262b821756295c58d', radix: 16);
    for (final byte in utf8.encode(name)) {
      hash = ((hash ^ BigInt.from(byte)) * prime) & mask;
    }
    return 'profile.${hash.toRadixString(16).padLeft(32, '0')}';
  }
}
