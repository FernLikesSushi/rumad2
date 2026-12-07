import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../src/rust/api/mirror_types.dart';

/// Asks which [Term] to answer the remote's term prompt with. Returns null
/// if the user dismissed the dialog.
Future<Term?> showTermPrompt(BuildContext context) {
  final l10n = context.l10n;
  return showDialog<Term>(
    context: context,
    builder: (context) => SimpleDialog(
      title: Text(l10n.termPromptTitle),
      children: [
        for (final term in Term.values)
          SimpleDialogOption(
            onPressed: () => Navigator.of(context).pop(term),
            child: Text(termLabel(l10n, term)),
          ),
      ],
    ),
  );
}

String termLabel(AppLocalizations l10n, Term term) => switch (term) {
  Term.firstSemester => l10n.enrollDialogTermsFirstSemester,
  Term.secondSemester => l10n.enrollDialogTermsSecondSemester,
  Term.firstSummer => l10n.enrollDialogTermsFirstSummer,
  Term.secondSummer => l10n.enrollDialogTermsSecondSummer,
};
