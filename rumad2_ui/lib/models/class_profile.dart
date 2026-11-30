import 'package:freezed_annotation/freezed_annotation.dart';

import '../src/rust/api/mirror_types.dart';

part 'class_profile.freezed.dart';

/// One section saved in a class profile. JSON matches the Solid app's
/// `rumad-class-profiles` storage, so exported files work in both.
@Freezed(fromJson: false, toJson: false)
abstract class Course with _$Course {
  const Course._();

  const factory Course({
    required String courseCode,
    required String section,

    /// Empty when no room is assigned yet.
    @Default('') String room,
    required String schedule,
    required int credits,

    /// Null when no professor is assigned yet.
    String? professor,
    @Default([]) List<Meeting> meetings,
  }) = _Course;

  bool isSame(String code, String section) =>
      courseCode == code && this.section == section;

  factory Course.fromJson(Map<String, dynamic> json) => Course(
    courseCode: json['courseCode'] as String,
    section: json['section'] as String,
    room: json['room'] as String? ?? '',
    schedule: json['schedule'] as String? ?? '',
    credits: (json['credits'] as num?)?.toInt() ?? 0,
    professor: json['professor'] as String?,
    meetings: [
      for (final m in json['meetings'] as List? ?? const [])
        Meeting(
          day: (m['day'] as num).toInt(),
          startMinutes: (m['startMinutes'] as num).toInt(),
          endMinutes: (m['endMinutes'] as num).toInt(),
        ),
    ],
  );

  Map<String, dynamic> toJson() => {
    'courseCode': courseCode,
    'section': section,
    'room': room,
    'schedule': schedule,
    'credits': credits,
    'professor': ?professor,
    'meetings': [
      for (final m in meetings)
        {
          'day': m.day,
          'startMinutes': m.startMinutes,
          'endMinutes': m.endMinutes,
        },
    ],
  };
}

@Freezed(fromJson: false, toJson: false)
abstract class ClassProfile with _$ClassProfile {
  const ClassProfile._();

  const factory ClassProfile({@Default([]) List<Course> courses}) =
      _ClassProfile;

  int get totalCredits => courses.fold(0, (sum, c) => sum + c.credits);

  factory ClassProfile.fromJson(Map<String, dynamic> json) => ClassProfile(
    courses: [
      for (final c in json['courses'] as List)
        Course.fromJson(c as Map<String, dynamic>),
    ],
  );

  Map<String, dynamic> toJson() => {
    'courses': [for (final c in courses) c.toJson()],
  };
}

/// Every saved profile, and which one the page shows.
@Freezed(fromJson: false, toJson: false)
abstract class ClassEditorState with _$ClassEditorState {
  const ClassEditorState._();

  const factory ClassEditorState({
    @Default({}) Map<String, ClassProfile> profiles,
    String? selectedProfileName,
  }) = _ClassEditorState;

  ClassProfile? get selectedProfile =>
      selectedProfileName == null ? null : profiles[selectedProfileName];

  factory ClassEditorState.fromJson(Map<String, dynamic> json) =>
      ClassEditorState(
        profiles: {
          for (final MapEntry(:key, :value)
              in (json['profiles'] as Map<String, dynamic>).entries)
            key: ClassProfile.fromJson(value as Map<String, dynamic>),
        },
        selectedProfileName: json['selectedProfileName'] as String?,
      );

  Map<String, dynamic> toJson() => {
    'profiles': {
      for (final MapEntry(:key, :value) in profiles.entries)
        key: value.toJson(),
    },
    'selectedProfileName': selectedProfileName,
  };
}
