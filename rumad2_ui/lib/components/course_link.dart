import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../provider/syllabi.dart';
import 'text_link.dart';

/// A course code that opens its syllabus, or plain text if it has none.
class CourseLink extends ConsumerWidget {
  const CourseLink({super.key, required this.course, this.text});

  /// With or without the space ("HIST 3455" or "HIST3455").
  final String course;

  /// Shown instead of [course].
  final String? text;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final url = ref.watch(
      syllabiProvider.select((s) => s.value?[normalizeCourseCode(course)]),
    );
    return TextLink(
      text: text ?? course,
      tooltip: url,
      onTap: url == null
          ? null
          : () =>
                launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
    );
  }
}
