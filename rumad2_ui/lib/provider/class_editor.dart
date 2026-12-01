import 'dart:convert';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:share_plus/share_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/class_profile.dart';
import 'preferences.dart';

part 'class_editor.g.dart';

const _jsonFiles = XTypeGroup(
  label: 'JSON',
  extensions: ['json'],
  // iOS ignores [extensions] and requires a UTI, or the picker throws.
  uniformTypeIdentifiers: ['public.json'],
);

/// Saved class profiles, persisted on every change.
@Riverpod(keepAlive: true)
class ClassEditor extends _$ClassEditor {
  @override
  ClassEditorState build() {
    final saved = ref
        .watch(sharedPreferencesProvider)
        .getString(classProfilesKey);
    if (saved == null) return const ClassEditorState();
    try {
      return ClassEditorState.fromJson(
        jsonDecode(saved) as Map<String, dynamic>,
      );
    } catch (_) {
      // Corrupt entry: start fresh.
      return const ClassEditorState();
    }
  }

  void _set(ClassEditorState value) {
    state = value;
    ref
        .read(sharedPreferencesProvider)
        .setString(classProfilesKey, jsonEncode(value.toJson()));
  }

  void select(String? name) => _set(state.copyWith(selectedProfileName: name));

  /// Replaces every profile with ones merged by sync. Clears the selection
  /// if the selected profile was deleted on another device.
  void replaceProfiles(Map<String, ClassProfile> profiles) {
    final selected = state.selectedProfileName;
    _set(
      state.copyWith(
        profiles: profiles,
        selectedProfileName: profiles.containsKey(selected) ? selected : null,
      ),
    );
  }

  /// Creates an empty profile and selects it.
  void create(String name) => _set(
    state.copyWith(
      profiles: {...state.profiles, name: const ClassProfile()},
      selectedProfileName: name,
    ),
  );

  /// Adds [course] to the selected profile. False if it's already there.
  bool addCourse(Course course) => _editCourses((courses) {
    if (courses.any((c) => c.isSame(course.courseCode, course.section))) {
      return null;
    }
    return [...courses, course];
  });

  /// Removes [course] from the selected profile. False if it wasn't there.
  bool removeCourse(Course course) => _editCourses((courses) {
    final kept = [
      for (final c in courses)
        if (!c.isSame(course.courseCode, course.section)) c,
    ];
    return kept.length == courses.length ? null : kept;
  });

  /// Applies [edit] to the selected profile's courses. Returning null means
  /// "no change".
  bool _editCourses(List<Course>? Function(List<Course>) edit) {
    final name = state.selectedProfileName;
    final profile = state.selectedProfile;
    if (name == null || profile == null) return false;
    final courses = edit(profile.courses);
    if (courses == null) return false;
    _set(
      state.copyWith(
        profiles: {
          ...state.profiles,
          name: profile.copyWith(courses: courses),
        },
      ),
    );
    return true;
  }

  /// Exports the selected profile: the share sheet on phones, a save
  /// dialog elsewhere. [shareOrigin] anchors the sheet on iPad. Returns the
  /// profile's name, or null if cancelled.
  Future<String?> exportSelected({Rect? shareOrigin}) async {
    final name = state.selectedProfileName;
    final profile = state.selectedProfile;
    if (name == null || profile == null) return null;

    final json = const JsonEncoder.withIndent('  ')
        .convert({'name': name, 'profile': profile.toJson()});
    final file = XFile.fromData(
      utf8.encode(json),
      mimeType: 'application/json',
    );
    final fileName = '$name.json';

    final isMobile = switch (defaultTargetPlatform) {
      TargetPlatform.android || TargetPlatform.iOS => true,
      _ => false,
    };
    if (isMobile) {
      final result = await SharePlus.instance.share(
        ShareParams(
          files: [file],
          // `fromData` files have no name of their own on mobile.
          fileNameOverrides: [fileName],
          sharePositionOrigin: shareOrigin,
        ),
      );
      return result.status == ShareResultStatus.dismissed ? null : name;
    }

    final location = await getSaveLocation(
      suggestedName: fileName,
      acceptedTypeGroups: const [_jsonFiles],
    );
    if (location == null) return null;
    await file.saveTo(location.path);
    return name;
  }

  /// Adds and selects the profile in a file the user picks. A name taken by
  /// different courses gets " (2)", " (3)", ... appended. Returns the name
  /// it was saved under, or null if cancelled.
  Future<String?> importFromFile() async {
    final file = await openFile(acceptedTypeGroups: const [_jsonFiles]);
    if (file == null) return null;
    final json = jsonDecode(await file.readAsString());
    if (json
        case {
          'name': final String name,
          'profile': final Map<String, dynamic> data,
        }
        when name.isNotEmpty) {
      final profile = ClassProfile.fromJson(data);
      var target = name;
      for (
        var n = 2;
        state.profiles.containsKey(target) && state.profiles[target] != profile;
        n++
      ) {
        target = '$name ($n)';
      }
      _set(
        state.copyWith(
          profiles: {...state.profiles, target: profile},
          selectedProfileName: target,
        ),
      );
      return target;
    }
    throw const FormatException('not a class profile file');
  }
}
