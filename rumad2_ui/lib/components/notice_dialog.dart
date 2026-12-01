import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../util/session_error.dart';

// Re-exported so callers showing errors reach the message mapper too.
export '../util/session_error.dart' show errorMessage;

Future<void> showNoticeDialog({
  required BuildContext context,
  required String title,
  required String message,
}) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      // Remote rejection texts can run long (and now carry screen diffs).
      content: SingleChildScrollView(child: Text(message)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.close),
        ),
      ],
    ),
  );
}

Future<void> showErrorDialog(BuildContext context, Object error) =>
    showNoticeDialog(
      context: context,
      title: context.l10n.errorTitle,
      message: errorMessage(error),
    );
