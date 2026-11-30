import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:rumad2_ui/models/class_profile.dart';
import 'package:rumad2_ui/sync/cloudkit_backend.dart';
import 'package:rumad2_ui/sync/engine.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

ClassProfile profile(String code) => ClassProfile(
  courses: [Course(courseCode: code, section: '010', schedule: '', credits: 3)],
);

/// In-memory remote with a controllable event stream.
class FakeBackend implements SyncBackend {
  final remote = <String, String>{};
  final controller = StreamController<SyncEvent>();

  @override
  String get id => 'fake';
  @override
  Future<Map<String, String>> list() async => {...remote};
  @override
  Future<void> put(String name, String json) async => remote[name] = json;
  @override
  Future<void> remove(String name) async => remote.remove(name);
  @override
  Stream<SyncEvent> get events => controller.stream;
}

/// Lets queued pulls and pushes run.
Future<void> settle() => Future<void>.delayed(Duration.zero);

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  group('reconcile', () {
    final a = profile('A'), b = profile('B');
    final aJson = serializeProfile(a), bJson = serializeProfile(b);

    test('takes new and remotely changed profiles', () {
      final r = reconcile({'x': a}, {'x': bJson, 'y': aJson}, {'x': aJson});
      expect(r.profiles, {'x': b, 'y': a});
      expect(r.conflicts, isEmpty);
    });

    test('keeps both copies when both sides changed', () {
      final r = reconcile({'x': a}, {'x': bJson}, {'x': 'old'});
      expect(r.profiles, {'x': b, 'x (2)': a});
      expect(r.conflicts.single.copy, 'x (2)');
    });

    test('drops profiles deleted elsewhere, but not without a base', () {
      expect(reconcile({'x': a}, {}, {'x': aJson}).profiles, isEmpty);
      expect(reconcile({'x': a}, {}, null).profiles, {'x': a});
    });
  });

  test('serializes with sorted keys, like the Solid app', () {
    expect(
      serializeProfile(profile('A')),
      '{"courses":[{"courseCode":"A","credits":3,"meetings":[],'
      '"room":"","schedule":"","section":"010"}]}',
    );
  });

  test('record names are stable and fit CloudKit', () {
    expect(
      CloudKitBackend.recordName(''),
      'profile.6c62272e07bb014262b821756295c58d',
    );
    expect(
      CloudKitBackend.recordName('A'),
      isNot(CloudKitBackend.recordName('B')),
    );
    expect(
      CloudKitBackend.recordName('Plan larguísimo ' * 40).length,
      lessThanOrEqualTo(255),
    );
  });

  group('SyncEngine', () {
    late FakeBackend backend;
    late Profiles local;
    late SyncEngine engine;
    late List<SyncNotice> notices;

    setUp(() async {
      backend = FakeBackend();
      local = {};
      engine = SyncEngine(
        backend,
        readProfiles: () => local,
        replaceProfiles: (p) => local = p,
        storage: SharedPreferencesAsync(),
      );
      notices = [];
      engine.notices.listen(notices.add);
    });

    test('first sync merges both sides', () async {
      local = {'mine': profile('A')};
      backend.remote['theirs'] = serializeProfile(profile('B'));
      await engine.start();
      await settle();
      expect(local.keys, unorderedEquals(['mine', 'theirs']));
      expect(backend.remote.keys, unorderedEquals(['mine', 'theirs']));
    });

    test('pushes local edits and deletions', () async {
      local = {'x': profile('A')};
      await engine.start();
      await settle();
      local = {'y': profile('B')};
      engine.schedulePush();
      await settle();
      expect(backend.remote.keys, ['y']);
    });

    test('a rejected save keeps both versions', () async {
      local = {'x': profile('A')};
      await engine.start();
      await settle();

      // Another device saved first; the remote now holds its version.
      local = {'x': profile('Mine')};
      backend.remote['x'] = serializeProfile(profile('Theirs'));
      backend.controller.add(const RemoteConflict('x'));
      await settle();

      expect(local['x'], profile('Theirs'));
      expect(local['x (2)'], profile('Mine'));
      expect(notices.single, isA<ConflictCopy>());
    });
  });
}
