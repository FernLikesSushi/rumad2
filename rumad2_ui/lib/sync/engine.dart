// Service-agnostic sync for class profiles (port of the Solid app's
// `data/sync/engine.ts`). A service (iCloud, later Google Drive, ...) only
// implements [SyncBackend]: it stores name -> JSON strings and reports when
// they changed elsewhere. Everything else happens here:
// - On start and on every remote change, pull re-reads the whole remote copy
//   and merges it with [reconcile]. Profile data is small, so reading all of
//   it is simpler than tracking individual changes.
// - On a local edit, push uploads only the profiles that differ from the
//   last synced snapshot, plus removals.
// The local copy (`classEditorProvider`) stays the one the app reads, so
// offline, or with no sync service, nothing changes.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/class_profile.dart';

/// What a [SyncBackend] reports.
sealed class SyncEvent {
  const SyncEvent();
}

/// The remote copy changed elsewhere.
class RemoteChanged extends SyncEvent {
  const RemoteChanged();
}

/// The remote copy may be unrelated to what this device last synced (first
/// download, account switch), so nothing missing from it counts as a
/// deletion.
class RemoteReset extends SyncEvent {
  const RemoteReset();
}

class RemoteQuotaExceeded extends SyncEvent {
  const RemoteQuotaExceeded();
}

/// The remote rejected this device's copy of [name] because another device
/// changed it first. The next pull treats it as changed on both sides.
class RemoteConflict extends SyncEvent {
  const RemoteConflict(this.name);
  final String name;
}

abstract interface class SyncBackend {
  /// Namespaces this device's sync bookkeeping.
  String get id;
  Future<Map<String, String>> list();
  Future<void> put(String name, String json);
  Future<void> remove(String name);
  Stream<SyncEvent> get events;
}

/// Something sync wants the user to know; shown as a snackbar.
sealed class SyncNotice {
  const SyncNotice();
}

/// [name] changed both here and elsewhere: the remote copy kept the name,
/// the local one was saved as [copy].
class ConflictCopy extends SyncNotice {
  const ConflictCopy(this.name, this.copy);
  final String name;
  final String copy;
}

class QuotaExceeded extends SyncNotice {
  const QuotaExceeded();
}

typedef Profiles = Map<String, ClassProfile>;

/// name -> [serializeProfile] JSON, as last agreed with the remote. Strings,
/// so "did this change?" is a plain comparison.
typedef Snapshot = Map<String, String>;

/// Three-way merge of [local] with [remote], using [last] (the snapshot both
/// sides agreed on) to tell who changed what. When both sides changed a
/// profile, the remote one keeps the name and the local one is kept as
/// "Name (2)". Pure, so it's testable on its own.
({Profiles profiles, List<ConflictCopy> conflicts}) reconcile(
  Profiles local,
  Snapshot remote,
  Snapshot? last,
) {
  final profiles = {...local};
  final conflicts = <ConflictCopy>[];

  for (final MapEntry(key: name, value: json) in remote.entries) {
    final mine = local[name];
    final mineJson = mine == null ? null : serializeProfile(mine);
    if (mineJson == json) continue;
    final theirs = ClassProfile.fromJson(
      jsonDecode(json) as Map<String, dynamic>,
    );
    if (mineJson == null || mineJson == last?[name]) {
      // New remotely, or only the remote changed.
      profiles[name] = theirs;
    } else if (json != last?[name]) {
      // Both changed.
      var n = 2;
      while (profiles.containsKey('$name ($n)') ||
          remote.containsKey('$name ($n)')) {
        n++;
      }
      final copy = '$name ($n)';
      profiles[copy] = mine!;
      profiles[name] = theirs;
      conflicts.add(ConflictCopy(name, copy));
    }
    // Otherwise only the local copy changed: push uploads it.
  }
  for (final name in local.keys) {
    // Deleted elsewhere.
    if (!remote.containsKey(name) && last?[name] != null) {
      profiles.remove(name);
    }
  }
  return (profiles: profiles, conflicts: conflicts);
}

/// A profile's stable JSON form: object keys sorted, so equal profiles always
/// serialize identically, and the same as the Solid app's.
String serializeProfile(ClassProfile profile) =>
    jsonEncode(_sortKeys(profile.toJson()));

Object? _sortKeys(Object? value) => switch (value) {
  Map() => {
    for (final key in (value.keys.cast<String>().toList()..sort()))
      key: _sortKeys(value[key]),
  },
  List() => [for (final v in value) _sortKeys(v)],
  _ => value,
};

/// Runs sync against one [SyncBackend] until [dispose].
class SyncEngine {
  SyncEngine(
    this.backend, {
    required this.readProfiles,
    required this.replaceProfiles,
    SharedPreferencesAsync? storage,
  }) : _storage = storage ?? SharedPreferencesAsync();

  final SyncBackend backend;
  final Profiles Function() readProfiles;

  /// Writes merged profiles back; clears the selection if it was deleted.
  final void Function(Profiles) replaceProfiles;
  final SharedPreferencesAsync _storage;

  final _notices = StreamController<SyncNotice>.broadcast();
  StreamSubscription<SyncEvent>? _events;

  /// Pulls and pushes run one at a time, so a pull never sees a half-done
  /// push.
  Future<void> _queue = Future.value();

  /// The base of the three-way merge: what this device and the remote last
  /// agreed on. Saved on the device because it must survive restarts and
  /// each device has its own; keyed by backend so switching services never
  /// merges against another's base. Null (nothing saved yet, or after a
  /// "reset") means nothing counts as deleted: at worst a profile deleted
  /// elsewhere comes back, never the reverse.
  Snapshot? _synced;

  String get _storageKey => 'rumad-sync-${backend.id}';

  Stream<SyncNotice> get notices => _notices.stream;

  Future<void> start() async {
    try {
      final saved = await _storage.getString(_storageKey);
      if (saved != null) {
        _synced = (jsonDecode(saved) as Map<String, dynamic>).cast();
      }
    } catch (_) {
      // Unreadable base: merge without one.
    }
    _events = backend.events.listen((event) {
      if (event is RemoteQuotaExceeded) {
        _notices.add(const QuotaExceeded());
        return;
      }
      _enqueue(() async {
        switch (event) {
          case RemoteReset():
            _synced = null;
          // Forgetting the agreed version makes [reconcile] see both sides
          // as changed, so it keeps this device's copy too.
          case RemoteConflict(:final name):
            _synced?.remove(name);
          case RemoteChanged() || RemoteQuotaExceeded():
            break;
        }
        await _pull();
      });
    });
    _enqueue(_pull);
  }

  /// Uploads local changes; call after every local edit.
  void schedulePush() => _enqueue(_push);

  Future<void> dispose() async {
    await _events?.cancel();
    await _notices.close();
  }

  void _enqueue(Future<void> Function() task) {
    _queue = _queue.then((_) => task()).catchError((Object e) {
      debugPrint('[sync:${backend.id}] $e');
    });
  }

  /// Reads profiles when it runs, not when queued, so a push queued behind a
  /// pull never uploads pre-merge profiles.
  Future<void> _push([Profiles? profiles]) async {
    profiles ??= readProfiles();
    final done = _synced ??= {};
    final ops = <Future<void>>[];
    for (final MapEntry(key: name, value: profile) in profiles.entries) {
      final json = serializeProfile(profile);
      if (done[name] == json) continue;
      ops.add(backend.put(name, json).then((_) => done[name] = json));
    }
    for (final name in done.keys.toList()) {
      if (profiles.containsKey(name)) continue;
      ops.add(backend.remove(name).then((_) => done.remove(name)));
    }
    // Failures stay out of the snapshot and retry on the next push.
    await Future.wait(ops.map((op) => op.catchError((_) {})));
    await _save();
  }

  Future<void> _pull() async {
    final remote = await backend.list();
    final result = reconcile(readProfiles(), remote, _synced);
    replaceProfiles(result.profiles);
    _synced = {...remote};
    result.conflicts.forEach(_notices.add);
    // Uploads local-only and locally newer profiles.
    await _push(result.profiles);
  }

  /// A failed save only means the next launch merges against an older base
  /// (an extra "Name (2)" at worst, never a lost profile), so it's ignored.
  Future<void> _save() async {
    try {
      await _storage.setString(_storageKey, jsonEncode(_synced));
    } catch (_) {}
  }
}
