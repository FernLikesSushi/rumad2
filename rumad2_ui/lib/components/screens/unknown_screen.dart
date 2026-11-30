import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../provider/preferences.dart';
import '../../provider/session.dart';
import '../../src/rust/api/mirror_types.dart';
import '../layout.dart';
import '../menu_icons.dart';
import '../option_buttons.dart';
import '_actions.dart';

/// Fallback for any remote screen not yet modeled as its own [TuiScreen]
/// variant — raw text (dev-mode only) plus scraped options plus a free-text
/// line input so it stays navigable.
class UnknownScreenView extends ConsumerStatefulWidget {
  const UnknownScreenView({super.key, required this.screen});

  final UnknownScreen screen;

  @override
  ConsumerState<UnknownScreenView> createState() => _UnknownScreenViewState();
}

class _UnknownScreenViewState extends ConsumerState<UnknownScreenView> {
  final _line = TextEditingController();

  @override
  void dispose() {
    _line.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final busy = ref.watch(rumadBusyProvider);
    final devMode = ref.watch(preferencesProvider.select((p) => p.devMode));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.unknownHint,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        if (devMode) ...[
          const SizedBox(height: Spacing.sm),
          Container(
            padding: const EdgeInsets.all(Spacing.sm),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(8),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SelectableText(
                widget.screen.raw,
                style: const TextStyle(fontFamily: 'monospace'),
              ),
            ),
          ),
        ],
        if (widget.screen.options.isNotEmpty) ...[
          const SizedBox(height: Spacing.md),
          OptionButtons(
            options: widget.screen.options,
            busy: busy,
            onChoose: (key) =>
                runSession(context, ref, (s) => s.select(key: key)),
            menu: const IconMenu.unknown(),
          ),
        ],
        const SizedBox(height: Spacing.md),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _line,
                decoration: InputDecoration(
                  hintText: l10n.sendPlaceholder,
                  border: const OutlineInputBorder(),
                ),
                textCapitalization: TextCapitalization.characters,
                autocorrect: false,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _submit(busy),
                enabled: !busy,
              ),
            ),
            const SizedBox(width: Spacing.sm),
            FilledButton(
              onPressed: busy ? null : () => _submit(busy),
              child: Text(l10n.send),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _submit(bool busy) async {
    if (busy) return;
    final text = _line.text;
    _line.clear();
    await runSession(context, ref, (s) => s.line(text: text));
  }
}
