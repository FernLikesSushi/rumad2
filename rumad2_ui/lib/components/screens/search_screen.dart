import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../provider/session.dart';
import '../../src/rust/api/mirror_types.dart';
import '../layout.dart';
import '_actions.dart';

/// Free-text course-code search prompt (HorarioCurso / HorarioSeccion).
/// Mirrors Solid's SearchScreen: centered, title + hint + input + Send.
class SearchScreenView extends ConsumerStatefulWidget {
  const SearchScreenView({super.key, required this.screen});

  final SearchScreen screen;

  @override
  ConsumerState<SearchScreenView> createState() => _SearchScreenViewState();
}

class _SearchScreenViewState extends ConsumerState<SearchScreenView> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final busy = ref.watch(rumadBusyProvider);
    final hint = switch (widget.screen.search) {
      SearchKind.horarioCurso => l10n.searchHintsHorarioCurso,
      SearchKind.horarioSeccion => l10n.searchHintsHorarioSeccion,
    };

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.horarioMatriculaTitle,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: Spacing.sm),
            Text(
              hint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: Spacing.md),
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: l10n.sendPlaceholder,
                border: const OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.characters,
              autocorrect: false,
              autofocus: true,
              textInputAction: TextInputAction.search,
              enabled: !busy,
              onSubmitted: (_) => _submit(busy),
            ),
            const SizedBox(height: Spacing.md),
            FilledButton.icon(
              onPressed: busy ? null : () => _submit(busy),
              icon: const Icon(LucideIcons.send),
              label: Text(l10n.send),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit(bool busy) async {
    if (busy) return;
    final value = _controller.text;
    _controller.clear();
    await runSession(context, ref, (s) => s.line(text: value));
  }
}
