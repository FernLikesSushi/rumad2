import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../router/router.dart';
import 'text_link.dart';

/// A room code that opens it on the map. Plain text when there's no room.
class RoomLink extends StatelessWidget {
  const RoomLink({super.key, required this.room, this.text});

  final String room;

  /// Shown instead of [room].
  final String? text;

  @override
  Widget build(BuildContext context) {
    // TODO: roomless courses (online) may still carry a placeholder code.
    final code = room.replaceAll(RegExp(r'\s+'), '').toUpperCase();
    return TextLink(
      text: text ?? room,
      color: Theme.of(context).colorScheme.secondary,
      onTap: code.isEmpty ? null : () => context.go(Routes.mapRoom(code)),
    );
  }
}
