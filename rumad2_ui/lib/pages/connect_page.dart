import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rumad2_ui/components/Icon.dart';

import '../components/fading_text.dart';
import '../components/app_toast.dart';
import '../components/layout.dart';
import '../components/notice_dialog.dart';
import '../components/page_app_bar.dart';
import '../l10n/l10n.dart';
import '../models/quotes.dart';
import '../provider/preferences.dart';
import '../provider/session.dart';
import '../router/router.dart';
import '../util/haptics.dart';

/// Port of the Solid app's `Connect` page: taglines, a rotating quote, and
/// the button into the session.
class ConnectPage extends ConsumerStatefulWidget {
  const ConnectPage({super.key});

  @override
  ConsumerState<ConnectPage> createState() => _ConnectPageState();
}

class _ConnectPageState extends ConsumerState<ConnectPage> {
  /// Easter egg: typing this anywhere on the page toggles Loki mode.
  static const _lokiCode = 'loki';

  final _quotes = shuffledQuotes();
  String _typed = '';

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  bool _onKey(KeyEvent event) {
    final char = event.character;
    if (event is! KeyDownEvent || char == null || char.length != 1) {
      return false;
    }
    // Only while this page is on screen: not under /session, not on a
    // hidden tab.
    final onScreen =
        (ModalRoute.of(context)?.isCurrent ?? false) &&
        TickerMode.valuesOf(context).enabled;
    if (!onScreen) return false;

    final typed = _typed + char.toLowerCase();
    _typed = typed.substring(
      (typed.length - _lokiCode.length).clamp(0, typed.length),
    );
    if (_typed != _lokiCode) return false;

    final next = !ref.read(preferencesProvider).lokiMode;
    ref.read(preferencesProvider.notifier).setLokiMode(next);
    if (next) {
      showAppToast(context, context.l10n.lokiModeToast);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // With a session still alive (reachable via the Home tab or a
      // resume bounce), this page gets the session chrome: logout leading,
      // never a back arrow.
      appBar: PageAppBar(
        title: context.l10n.navConnect,
        session: ref.watch(rumadSessionProvider.select((s) => s != null)),
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(Spacing.md),
          child: Column(
            children: [
              Expanded(child: iconCircle()),

              // The intro gets the bulk of the height and the button sits
              // low, where the thumb already is on a phone.
              Expanded(flex: 4, child: _introArea(context)),
              Expanded(child: Center(child: _connectButton(context))),
            ],
          ),
        ),
      ),
    );
  }

  Widget iconCircle() => CircleAvatar(
    radius: 64,
    backgroundColor: Theme.of(context).colorScheme.primaryContainer,
    child: const Padding(padding: EdgeInsets.all(2.0), child: RumadIcon()),
  );

  /// The intro, shrunk to fit short windows (mobile, landscape) instead of
  /// overflowing. Text still wraps at the available width; only when the
  /// wrapped block is taller than the slot does it scale down.
  Widget _introArea(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) => FittedBox(
        fit: BoxFit.scaleDown,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: box.maxWidth),
          child: _intro(context),
        ),
      ),
    );
  }

  /// The Loki badge, taglines and rotating quote.
  Widget _intro(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final h1 = text.headlineLarge;
    final h2 = text.titleLarge;
    final lokiMode = ref.watch(preferencesProvider.select((p) => p.lokiMode));

    return Column(
      spacing: Spacing.sm,
      children: [
        if (lokiMode) _lokiBadge(context),
        Text(l10n.connectTagline1, style: h1, textAlign: TextAlign.center),
        Text(l10n.connectTagline2, style: h2, textAlign: TextAlign.center),
        Text(l10n.connectTagline3, style: h2, textAlign: TextAlign.center),
        FadingText(texts: _quotes, style: h2),
      ],
    );
  }

  Widget _lokiBadge(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Badge(
      label: Text(context.l10n.lokiModeBadge),
      backgroundColor: colors.secondary,
      textColor: colors.onSecondary,
      padding: const EdgeInsets.symmetric(horizontal: Spacing.sm),
    );
  }

  Widget _connectButton(BuildContext context) {
    final connecting = ref
        .watch(RumadSessionNotifier.connectMutation)
        .isPending;
    final connected = ref.watch(rumadSessionProvider.select((s) => s != null));

    final icon = !connecting
        ? const Icon(LucideIcons.pawPrint)
        : const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          );
    final label = connected ? context.l10n.resumeSession : context.l10n.connect;

    return OutlinedButton(
      onPressed: connecting ? null : () => _connect(context),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: Spacing.xs,
        children: [icon, Text(label)],
      ),
    );
  }

  Future<void> _connect(BuildContext context) async {
    await hapticLight();
    // The button only reads "Resume session" when one is already alive; that
    // session's TUI screen is the destination, so skip the launcher. The
    // launcher is a fresh-connect step — sessions made by the enrollment
    // runner never saw it, and resuming one shouldn't start there.
    final resuming = ref.read(rumadSessionProvider) != null;
    try {
      await RumadSessionNotifier.connectMutation.run(
        ref,
        (tx) => tx.get(rumadSessionProvider.notifier).connect(),
      );
    } catch (error) {
      if (context.mounted) await showErrorDialog(context, error);
      return;
    }
    if (!context.mounted) return;
    context.go(resuming ? Routes.session : Routes.simple);
  }
}
