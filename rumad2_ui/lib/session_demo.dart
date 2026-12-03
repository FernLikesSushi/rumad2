// The whole RumadSession flow, printed to the console. Connects to the real
// server with the shared account. Run with:
//   flutter run -d linux -t lib/session_demo.dart

// ignore_for_file: avoid_print

import 'package:rumad2_ui/src/rust/api/mirror_types.dart';
import 'package:rumad2_ui/src/rust/api/session.dart';
import 'package:rumad2_ui/src/rust/frb_generated.dart';

Future<void> main() async {
  // 1. Load the Rust library once, before any other call.
  await RustLib.init();

  // 2. Connect. No username/password means the shared student account.
  final session = await RumadSession.connect(
    options: const ConnectOptions(settleTimeoutSecs: 120),
  );

  // 3. Listen. Every screen arrives here, in order, starting with the
  //    current one; the stream ends after `Disconnected`.
  final done = session.screens().forEach((s) => print(describe(s)));

  try {
    // 4. Send commands. They only say whether they worked; the screens they
    //    lead to come in on the stream above.
    await session.select(key: '5'); // MainMenu -> "Ver otra informacion"
    await session.exit(); // back to MainMenu

    // 5. Or let Rust drive several steps. Without credentials a flow that
    //    needs Login stops there.
    await session.runFlow(
      flow: Flow.curriculum,
      term: Term.firstSemester,
      credentials: null,
    );
  } on SessionError catch (e) {
    // 6. Failures are typed.
    switch (e) {
      case SessionError_CredentialsRejected(:final field0):
        print('login rejected: $field0');
      case SessionError_Unavailable(:final field0):
        print('service down: $field0');
      case SessionError_NotConnected():
        print('session ended');
      case SessionError_Failed(:final field0):
        print('failed: $field0');
    }
  }

  // 7. Log out. The stream gets `Disconnected` and ends.
  await session.close();
  await done;
}

/// One line per screen. `TuiScreen` is a sealed class, so this switch must
/// cover every kind.
String describe(ClassifiedScreen s) {
  final screen = switch (s.screen) {
    TuiScreen_Menu(:final field0) =>
      'Menu ${field0.menu.name}: ${field0.options.map((o) => o.key).join(' ')}',
    TuiScreen_Login() => 'Login form',
    TuiScreen_Matricula(:final field0) =>
      'Matricula, ${field0.courses.length} courses',
    TuiScreen_CourseResults(:final field0) =>
      'CourseResults ${field0.courseCode}, ${field0.sections.length} sections',
    TuiScreen_ConfirmedSchedule(:final field0) =>
      'ConfirmedSchedule, ${field0.courses.length} courses',
    TuiScreen_WeeklySchedule(:final field0) =>
      'WeeklySchedule, ${field0.rows.length} rows',
    TuiScreen_Search(:final field0) => 'Search ${field0.search.name}',
    TuiScreen_Curriculum() => 'Curriculum page',
    TuiScreen_Disconnected() => 'Disconnected',
    TuiScreen_Unknown() => 'Unknown screen',
  };
  final dialog = switch (s.dialog) {
    Dialog_Notice(:final message) => ' [notice: $message]',
    Dialog_Processing() => ' [processing...]',
    Dialog_CourseRefusal(:final reasons) =>
      ' [refused: ${reasons.join(' | ')}]',
    null => '',
  };
  return '$screen$dialog';
}
