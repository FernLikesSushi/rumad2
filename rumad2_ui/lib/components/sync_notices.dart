import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app_toast.dart';
import '../l10n/l10n.dart';
import '../provider/profile_sync.dart';
import '../sync/engine.dart';

/// Starts profile sync and shows its notices as snackbars. Goes in
/// `MaterialApp.builder`, inside its messenger and localizations.
class SyncNotices extends ConsumerWidget {
  const SyncNotices({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(profileSyncProvider, (_, next) {
      final notice = next.value;
      if (notice == null || next.isLoading) return;
      final l10n = context.l10n;
      final message = switch (notice) {
        ConflictCopy(:final name, :final copy) => l10n.syncConflictCopy(
          name,
          copy,
        ),
        QuotaExceeded() => l10n.syncQuotaExceeded,
      };
      showAppToast(context, message);
    });
    return child;
  }
}
