import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'syllabi.g.dart';

/// Inside the package: a `../` asset path is copied outside
/// `flutter_assets` and missing from builds.
const syllabiAsset = 'assets/syllabi.json';

/// "HIST 3455" and "hist3455" both become "HIST3455".
String normalizeCourseCode(String code) =>
    code.replaceAll(RegExp(r'\s+'), '').toUpperCase();

/// Each course's first syllabus URL, keyed by [normalizeCourseCode]. Courses
/// with no syllabus are left out.
Map<String, String> parseSyllabi(String json) {
  final raw = (jsonDecode(json) as Map<String, dynamic>).cast<String, List>();
  return {
    for (final MapEntry(:key, :value) in raw.entries)
      if (value.isNotEmpty) normalizeCourseCode(key): value.first as String,
  };
}

@Riverpod(keepAlive: true)
Future<Map<String, String>> syllabi(Ref ref) async =>
    parseSyllabi(await rootBundle.loadString(syllabiAsset));
