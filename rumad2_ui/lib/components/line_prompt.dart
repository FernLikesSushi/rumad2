import 'package:material_ui/material_ui.dart';

import 'layout.dart';

/// A line of free text with a Send button, for the remote screens that read a
/// typed answer (Matricula's Altas/Bajas/Cambio prompt and the Unknown
/// fallback). The caller owns the controller and decides what submitting
/// does, so the widget itself stays stateless.
class LinePrompt extends StatelessWidget {
  const LinePrompt({
    super.key,
    required this.controller,
    required this.hintText,
    required this.sendLabel,
    required this.onSubmit,
    this.enabled = true,
  });

  final TextEditingController controller;
  final String hintText;
  final String sendLabel;
  final VoidCallback onSubmit;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: hintText,
              border: const OutlineInputBorder(),
            ),
            textCapitalization: TextCapitalization.characters,
            autocorrect: false,
            textInputAction: TextInputAction.send,
            enabled: enabled,
            onSubmitted: (_) {
              if (enabled) onSubmit();
            },
          ),
        ),
        const SizedBox(width: Spacing.sm),
        FilledButton(
          onPressed: enabled ? onSubmit : null,
          child: Text(sendLabel),
        ),
      ],
    );
  }
}
