import 'package:material_ui/material_ui.dart';

import '../components/page_app_bar.dart';
import '../l10n/l10n.dart';

/// Stand-in for pages that aren't ported yet.
class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PageAppBar(title: title),
      body: Center(child: Text(context.l10n.notPortedYet)),
    );
  }
}
