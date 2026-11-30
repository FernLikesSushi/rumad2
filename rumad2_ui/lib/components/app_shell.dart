import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rumad2_ui/components/side_rail.dart';

import '../l10n/l10n.dart';
import 'app_footer.dart';
import 'layout.dart';

/// A tab's label and icon. The router pairs each one with its branch.
class NavDestination {
  const NavDestination({required this.label, required this.icon});
  final String Function(AppLocalizations l10n) label;
  final IconData icon;
}

/// Wraps every top-level page with navigation: a side rail from [Breakpoint.md]
/// up, a bottom bar below it. As in go_router's StatefulShellRoute example,
/// it has no app bar; each page's own Scaffold does.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell, required this.destinations});

  final StatefulNavigationShell shell;
  final List<NavDestination> destinations;

  void _select(int index) {
    // Re-tapping the current tab returns to that branch's first route.
    shell.goBranch(index, initialLocation: index == shell.currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    var width = MediaQuery.sizeOf(context).width;
    if (width >= Breakpoint.md) {
      return _navigationRail(context, l10n);
    }
    return _navigationBar(context, l10n);
  }

  Scaffold _navigationBar(BuildContext context, AppLocalizations l10n) {
    return Scaffold(
      body: _WithFooter(child: shell),
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: _select,
        destinations: [
          for (final d in destinations)
            NavigationDestination(icon: Icon(d.icon), label: d.label(l10n)),
        ],
      ),
    );
  }

  Widget _navigationRail(BuildContext context, AppLocalizations l10n) {
    return Scaffold(
      body: Row(
        children: [
          SideRail(
            selectedIndex: shell.currentIndex,
            onSelected: _select,
            destinations: destinations,
          ),
          const VerticalDivider(width: 1),
          Expanded(child: _WithFooter(child: shell)),
        ],
      ),
    );
  }
}

/// [child] with [AppFooter] under it, so every page gets the footer.
class _WithFooter extends StatelessWidget {
  const _WithFooter({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(child: child),
        const AppFooter(),
      ],
    );
  }
}
