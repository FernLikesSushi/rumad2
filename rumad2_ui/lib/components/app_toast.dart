import 'package:material_ui/material_ui.dart';

/// Shows a brief, app-wide transient message.
///
/// [ScaffoldMessenger] queues multiple snack bars instead of replacing the
/// currently visible message.
void showAppToast(BuildContext context, String message) {
  final colors = Theme.of(context).colorScheme;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      duration: const Duration(seconds: 3),
      behavior: SnackBarBehavior.floating,
      backgroundColor: colors.inverseSurface,
    ),
  );
}
