import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rumad2_ui/models/class_profile.dart';
import 'package:rumad2_ui/provider/class_editor.dart';
import 'package:rumad2_ui/provider/preferences.dart';
import 'package:rumad2_ui/src/rust/api/mirror_types.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

const course = Course(
  courseCode: 'QUIM3001',
  section: '010',
  room: 'Q-114',
  schedule: 'LWV 9:30-10:20am',
  credits: 4,
  meetings: [Meeting(day: 1, startMinutes: 570, endMinutes: 620)],
);

Future<ProviderContainer> container() async {
  final prefs = await createSharedPreferences();
  final c = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  addTearDown(c.dispose);
  return c;
}

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  test('reads the Solid app\'s JSON', () {
    final state = ClassEditorState.fromJson(
      jsonDecode('''
        {"profiles": {"Fall": {"courses": [{
          "courseCode": "QUIM3001", "section": "010", "room": "Q-114",
          "schedule": "LWV 9:30-10:20am", "credits": 4,
          "meetings": [{"day": 1, "startMinutes": 570, "endMinutes": 620}]
        }]}}, "selectedProfileName": "Fall"}
      ''') as Map<String, dynamic>,
    );
    expect(state.selectedProfile?.courses, [course]);
    expect(
      ClassEditorState.fromJson(
        jsonDecode(jsonEncode(state.toJson())) as Map<String, dynamic>,
      ),
      state,
    );
  });

  test('adds, dedupes, removes and persists courses', () async {
    var c = await container();
    final editor = c.read(classEditorProvider.notifier);
    editor.create('Fall');
    expect(editor.addCourse(course), isTrue);
    expect(editor.addCourse(course), isFalse);
    expect(c.read(classEditorProvider).selectedProfile?.totalCredits, 4);

    // A fresh container reads back what was saved.
    c = await container();
    expect(c.read(classEditorProvider).selectedProfile?.courses, [course]);
    final reloaded = c.read(classEditorProvider.notifier);
    expect(reloaded.removeCourse(course), isTrue);
    expect(reloaded.removeCourse(course), isFalse);
  });
}
