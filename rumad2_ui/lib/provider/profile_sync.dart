import 'package:riverpod/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../sync/engine.dart';
import '../sync/cloudkit_backend.dart';
import 'class_editor.dart';

part 'profile_sync.g.dart';

/// Sync services, best first; the first one available on this device is
/// used. To add one (e.g. Google Drive on Android), write a [SyncBackend]
/// and add its factory here.
final List<Future<SyncBackend?> Function()> syncBackends = [
  CloudKitBackend.create,
];

/// Syncs class profiles while listened to, and reports what the user should
/// know. Emits nothing when no sync service is available.
@Riverpod(keepAlive: true)
Stream<SyncNotice> profileSync(Ref ref) async* {
  for (final create in syncBackends) {
    final backend = await create();
    if (backend == null) continue;

    final editor = ref.read(classEditorProvider.notifier);
    final engine = SyncEngine(
      backend,
      readProfiles: () => ref.read(classEditorProvider).profiles,
      replaceProfiles: editor.replaceProfiles,
    );
    ref.onDispose(engine.dispose);
    ref.listen(
      classEditorProvider.select((s) => s.profiles),
      (_, _) => engine.schedulePush(),
    );

    await engine.start();
    yield* engine.notices;
    return;
  }
}
