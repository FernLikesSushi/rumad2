// AI-GENERATED FILE: written by Claude (Anthropic), not by a human.
// Review it with that in mind before changing or relying on it.

import 'package:flutter/services.dart';

import 'src/messages.g.dart';
import 'src/messages.g.dart' as pigeon show changes;

/// Something that happened on the CloudKit side.
sealed class CloudKitChange {
  const CloudKitChange();
}

/// Records changed on another device.
class CloudKitChanged extends CloudKitChange {
  const CloudKitChanged();
}

/// Account signed in, out or switched, or the zone was deleted: the records
/// may be unrelated to what this device last synced.
class CloudKitReset extends CloudKitChange {
  const CloudKitReset();
}

/// The user's iCloud storage is full.
class CloudKitQuotaExceeded extends CloudKitChange {
  const CloudKitQuotaExceeded();
}

/// Another device changed profile [name] first, so this device's save was
/// rejected; the stored record is now the server's version.
class CloudKitConflict extends CloudKitChange {
  const CloudKitConflict(this.name);
  final String name;
}

/// Named profiles stored as CloudKit records in the private database, synced
/// by `CKSyncEngine`. The native side keeps a local mirror, so reads and
/// writes are instant and work offline; uploads happen in the background.
abstract final class CloudKitSync {
  static final _host = CloudKitSyncHostApi();

  /// False below iOS 17 / macOS 14, without a configured container, or where
  /// the plugin doesn't exist (every platform but iOS and macOS).
  static Future<bool> available() async {
    try {
      return await _host.available();
    } on MissingPluginException {
      return false;
    } on PlatformException catch (e) {
      // Pigeon reports a missing native side as a channel error.
      if (e.code == 'channel-error') return false;
      rethrow;
    }
  }

  /// Every stored profile, as name -> JSON.
  static Future<Map<String, String>> list() => _host.list();

  /// Stores [json] for [name] under record [key] (CloudKit record names are
  /// limited, so keys are hashes of names).
  static Future<void> put(String key, String name, String json) =>
      _host.put(key, name, json);

  static Future<void> remove(String key) => _host.remove(key);

  /// Changes from the CloudKit side. Listening starts the sync engine.
  static Stream<CloudKitChange> get changes => pigeon.changes().map(
    (message) => switch (message.kind) {
      ChangeKind.changed => const CloudKitChanged(),
      ChangeKind.reset => const CloudKitReset(),
      ChangeKind.quotaExceeded => const CloudKitQuotaExceeded(),
      ChangeKind.conflict => CloudKitConflict(message.name ?? ''),
    },
  );
}
