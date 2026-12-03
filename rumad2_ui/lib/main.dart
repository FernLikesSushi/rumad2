import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rumad2_ui/components/connection_lost_notice.dart';
import 'package:rumad2_ui/components/sync_notices.dart';
import 'package:rumad2_ui/l10n/l10n.dart';
import 'package:rumad2_ui/provider/preferences.dart';
import 'package:rumad2_ui/router/router.dart';
import 'package:rumad2_ui/src/rust/frb_generated.dart';
import 'package:rumad2_ui/theme.dart';

Future<void> main() async {
  LucideIcons.forceCompileTimeTreeShaking();

  WidgetsFlutterBinding.ensureInitialized();
  await RustLib.init();
  final prefs = await createSharedPreferences();
  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const MyApp(),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(preferencesProvider.select((p) => p.locale));
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      locale: locale == null ? null : Locale(locale),
      routerConfig: router,
      // TODO: move to app shell?
      builder: (context, child) => SyncNotices(
        child: ConnectionLostNotice(
          navigatorKey: router.routerDelegate.navigatorKey,
          child: child!,
        ),
      ),
      themeMode: ThemeMode.system,
      theme: appTheme(Brightness.light),
      darkTheme: appTheme(Brightness.dark),

      onGenerateTitle: (context) => context.l10n.title,
      // English comes first, so it's the fallback for unsupported locales.
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
    );
  }
}
