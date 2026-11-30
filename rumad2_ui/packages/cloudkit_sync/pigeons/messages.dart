// Pigeon definitions for the Dart <-> Swift API. After editing, regenerate:
//   dart run pigeon --input pigeons/messages.dart

import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/src/messages.g.dart',
    swiftOut: 'darwin/cloudkit_sync/Sources/cloudkit_sync/Messages.g.swift',
    dartPackageName: 'cloudkit_sync',
  ),
)
/// Implemented in Swift by `CloudKitSyncPlugin`.
@HostApi()
abstract class CloudKitSyncHostApi {
  bool available();

  /// Every stored profile, as name -> JSON.
  Map<String, String> list();

  void put(String key, String name, String json);

  void remove(String key);
}

enum ChangeKind { changed, reset, quotaExceeded, conflict }

/// [name] is set for [ChangeKind.conflict] only.
class ChangeMessage {
  ChangeMessage({required this.kind, this.name});

  ChangeKind kind;
  String? name;
}

@EventChannelApi()
abstract class CloudKitSyncEventApi {
  ChangeMessage changes();
}
