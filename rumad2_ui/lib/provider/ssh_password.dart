import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'ssh_password.g.dart';

/// SSH password, kept in memory only (never persisted, like the Solid app).
@Riverpod(keepAlive: true)
class SshPassword extends _$SshPassword {
  @override
  String build() => '';

  void set(String value) => state = value;
}
