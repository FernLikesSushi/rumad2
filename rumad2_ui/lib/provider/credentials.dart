import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../src/rust/api/mirror_types.dart';

part 'credentials.g.dart';

/// Student credentials for scripted runs. Kept in memory only, like the
/// SSH password and the Solid app's original credential signal.
@Riverpod(keepAlive: true)
class StudentCredentials extends _$StudentCredentials {
  @override
  Credentials? build() => null;

  void save(Credentials value) => state = value;

  void forget() => state = null;
}
