import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import 'layout.dart';

/// The remote's own day letters, index = day - 1, so a hand-entered
/// schedule reads like a scraped one ("LW 4:00-5:15pm").
const _dayLetters = 'LMWJVS';
const _days = [1, 2, 3, 4, 5, 6];

/// One meeting time: its days and start-end, in minutes since midnight.
class TimeBlock {
  Set<int> days = {};
  int? start;
  int? end;

  /// Untouched blocks are skipped, so a section with no set time is allowed.
  bool get isFilled => days.isNotEmpty && start != null && end != null;
  bool get isValid => end! > start!;

  /// In the remote's format; am/pm goes on the end time only, as there.
  String get scheduleText {
    final letters = (days.toList()..sort())
        .map((d) => _dayLetters[d - 1])
        .join();
    return '$letters ${_clock(start!)}-${_clock(end!)}${end! >= 12 * 60 ? 'pm' : 'am'}';
  }

  static String _clock(int minutes) {
    final h = minutes ~/ 60 % 12;
    return '${h == 0 ? 12 : h}:${(minutes % 60).toString().padLeft(2, '0')}';
  }
}

/// Edits one [TimeBlock] in place, then calls [onChanged].
class TimeBlockEditor extends StatelessWidget {
  const TimeBlockEditor({
    super.key,
    required this.block,
    required this.onChanged,
    this.onRemove,
  });

  final TimeBlock block;
  final VoidCallback onChanged;

  /// Null for the last remaining block, which hides the remove button.
  final VoidCallback? onRemove;

  Future<void> _pick(BuildContext context, {required bool start}) async {
    final current = start ? block.start : block.end;
    // Touch platforms get the dial; desktops, with a keyboard, type the time.
    // TODO: fully adaptive picker (e.g. a Cupertino wheel on iOS).
    final isTouch = switch (Theme.of(context).platform) {
      TargetPlatform.android || TargetPlatform.iOS => true,
      _ => false,
    };

    final picked = await showTimePicker(
      context: context,
      initialTime: current == null
          ? TimeOfDay.now()
          : TimeOfDay(hour: current ~/ 60, minute: current % 60),
      initialEntryMode: isTouch
          ? TimePickerEntryMode.dial
          : TimePickerEntryMode.input,
    );
    if (picked == null) return;
    final minutes = picked.hour * 60 + picked.minute;
    if (start) {
      block.start = minutes;
    } else {
      block.end = minutes;
    }
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final weekdays = l10n.weekdaysShort;
    String label(int? minutes, String fallback) => minutes == null
        ? fallback
        : TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60).format(context);

    return InputDecorator(
      decoration: InputDecoration(
        labelText: l10n.classProfileColumnsSchedule,
        border: const OutlineInputBorder(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Spacing.sm,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SegmentedButton<int>(
              multiSelectionEnabled: true,
              emptySelectionAllowed: true,
              showSelectedIcon: false,
              segments: [
                for (final d in _days)
                  ButtonSegment(value: d, label: Text(weekdays[d - 1])),
              ],
              selected: block.days,
              onSelectionChanged: (days) {
                block.days = days;
                onChanged();
              },
            ),
          ),
          Row(
            spacing: Spacing.sm,
            children: [
              OutlinedButton(
                onPressed: () => _pick(context, start: true),
                child: Text(label(block.start, l10n.customSectionDialogStart)),
              ),
              const Text('-'),
              OutlinedButton(
                onPressed: () => _pick(context, start: false),
                child: Text(label(block.end, l10n.customSectionDialogEnd)),
              ),
              const Spacer(),
              if (onRemove != null)
                IconButton(
                  tooltip: l10n.customSectionDialogRemoveTime,
                  onPressed: onRemove,
                  icon: const Icon(LucideIcons.x),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
