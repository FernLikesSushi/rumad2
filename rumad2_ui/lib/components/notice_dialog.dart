import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../src/rust/api/session.dart';

Future<void> showNoticeDialog({
  required BuildContext context,
  required String title,
  required String message,
}) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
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

String errorMessage(Object error) => switch (error) {
  SessionError_Unavailable(:final field0) ||
  SessionError_CredentialsRejected(:final field0) ||
  SessionError_Failed(:final field0) => field0,
  SessionError_NotConnected() => error.toString(),
  _ => error.toString(),
};
