import 'package:freezed_annotation/freezed_annotation.dart';

part 'preferences.freezed.dart';

/// User settings persisted across launches; see `preferencesProvider`.
@freezed
abstract class Preferences with _$Preferences {
  const factory Preferences({
    @Default('') String username,

    /// Language code ("es"/"en"); null follows the system locale.
    String? locale,
    @Default(false) bool devMode,
    @Default(false) bool lokiMode,
  }) = _Preferences;
}
