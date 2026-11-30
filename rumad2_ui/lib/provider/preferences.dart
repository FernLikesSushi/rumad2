import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/preferences.dart';

part 'preferences.g.dart';

// Same keys as the Solid app's localStorage.
const _usernameKey = 'rumad-username';
const _localeKey = 'rumad-locale';
const _devModeKey = 'rumad-dev-mode';
const _lokiModeKey = 'rumad-loki-mode';

/// Read and written by `classEditorProvider`.
const classProfilesKey = 'rumad-class-profiles';

/// Creates the store [sharedPreferencesProvider] needs; await it in `main`.
Future<SharedPreferencesWithCache> createSharedPreferences() =>
    SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(
        allowList: {
          _usernameKey,
          _localeKey,
          _devModeKey,
          _lokiModeKey,
          classProfilesKey,
        },
      ),
    );

/// Overridden in `main` with the result of [createSharedPreferences].
@Riverpod(keepAlive: true)
SharedPreferencesWithCache sharedPreferences(Ref ref) =>
    throw UnimplementedError('override sharedPreferencesProvider');

@Riverpod(keepAlive: true)
class PreferencesNotifier extends _$PreferencesNotifier {
  SharedPreferencesWithCache get _prefs => ref.read(sharedPreferencesProvider);

  @override
  Preferences build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return Preferences(
      username: prefs.getString(_usernameKey) ?? '',
      locale: prefs.getString(_localeKey),
      devMode: prefs.getBool(_devModeKey) ?? false,
      lokiMode: prefs.getBool(_lokiModeKey) ?? false,
    );
  }

  Future<void> setUsername(String value) async {
    state = state.copyWith(username: value);
    await _prefs.setString(_usernameKey, value);
  }

  Future<void> setLocale(String? value) async {
    state = state.copyWith(locale: value);
    if (value == null) {
      await _prefs.remove(_localeKey);
    } else {
      await _prefs.setString(_localeKey, value);
    }
  }

  Future<void> setDevMode(bool value) async {
    state = state.copyWith(devMode: value);
    await _prefs.setBool(_devModeKey, value);
  }

  Future<void> setLokiMode(bool value) async {
    state = state.copyWith(lokiMode: value);
    await _prefs.setBool(_lokiModeKey, value);
  }
}
