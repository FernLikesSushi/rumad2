import 'dart:math' as math;

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../src/rust/api/mirror_types.dart';
import 'layout.dart';

/// What [WeekCalendar] plots: anything with a label and meetings.
/// [onRemove] adds a remove button to each of its boxes.
class CalendarEvent {
  const CalendarEvent({
    required this.label,
    required this.meetings,
    this.onRemove,
  });

  final String label;
  final List<Meeting> meetings;
  final VoidCallback? onRemove;
}

/// Tuesdays and Thursdays 10:30am-12:00pm are free for everyone, so every
/// calendar shows that block.
const _universalHourMeetings = [
  Meeting(day: 2, startMinutes: 10 * 60 + 30, endMinutes: 12 * 60),
  Meeting(day: 4, startMinutes: 10 * 60 + 30, endMinutes: 12 * 60),
];

/// Event colors, cycled so neighboring and overlapping events differ.
const _eventSeeds = [
  Colors.green,
  Colors.blue,
  Colors.purple,
  Colors.orange,
  Colors.teal,
  Colors.pink,
];

/// Plots [events] on a Monday-Saturday time grid, one color per event, so
/// conflicts show at a glance. Scrolls sideways when the days don't fit.
class WeekCalendar extends StatelessWidget {
  const WeekCalendar({
    super.key,
    required this.events,
    this.pxPerHour = 48.0,
  });

  final List<CalendarEvent> events;

  /// Vertical scale. Lower it in tight layouts (e.g. the session view)
  /// where the whole day otherwise doesn't fit on screen.
  final double pxPerHour;

  static const _days = [1, 2, 3, 4, 5, 6];
  static const _gutterWidth = 48.0;
  static const _headerHeight = 24.0;
  static const _minDayWidth = 96.0;

  /// Gap between a meeting box and its day's borders.
  static const _boxInset = 2.0;

  /// Gridlines stay faint so the events stand out.
  static const _lineAlpha = 0.6;

  /// The usual class day; widened only if a meeting falls outside it.
  static const _dayStart = 7 * _hour;
  static const _dayEnd = 19 * _hour;

  /// Minutes in an hour. Times are minutes since midnight throughout.
  static const _hour = 60;

  /// Pixels a span of [minutes] takes up on the grid, at [pxPerHour].
  double _height(int minutes) => minutes / _hour * pxPerHour;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final all = [
      CalendarEvent(
        label: context.l10n.universalHour,
        meetings: _universalHourMeetings,
      ),
      ...events,
    ];

    // The visible range: the usual class day, widened to fit every meeting,
    // then rounded out to whole hours so gridlines land cleanly.
    final meetings = all.expand((e) => e.meetings);
    final earliest = meetings.fold(
      _dayStart,
      (m, x) => math.min(m, x.startMinutes),
    );
    final latest = meetings.fold(_dayEnd, (m, x) => math.max(m, x.endMinutes));
    // Floor the start and ceil the end to the hour: 7:30am-6:15pm shows
    // 7am-7pm.
    final start = earliest ~/ _hour * _hour;
    final end = (latest / _hour).ceil() * _hour;
    // One gridline per hour from [start]; [end] is the grid's bottom edge.
    final hours = [for (var h = start; h < end; h += _hour) h];
    // [start] sits at y = 0, so a time t is at _height(t - start).
    final gridHeight = _height(end - start);

    final colors = [
      for (final seed in _eventSeeds)
        // Fidelity keeps the seed's saturation; the default mutes it.
        ColorScheme.fromSeed(
          seedColor: seed,
          brightness: theme.brightness,
          dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
        ).primary,
    ];

    final weekdays = context.l10n.weekdaysShort;
    final lineColor = theme.colorScheme.outlineVariant.withValues(
      alpha: _lineAlpha,
    );
    final labelStyle = calendarTextStyle(context)
        .copyWith(color: theme.colorScheme.onSurfaceVariant);

    // Hour labels, centered on their gridlines.
    final gutter = SizedBox(
      width: _gutterWidth,
      height: _headerHeight + gridHeight,
      child: Stack(
        children: [
          for (final h in hours)
            Positioned(
              // Below the day headers, so labels line up with the gridlines.
              top: _headerHeight + _height(h - start),
              right: Spacing.xs,
              // Shifts up half the text's height to center it on the line.
              child: FractionalTranslation(
                translation: const Offset(0, -0.5),
                child: Text(formatTime(h), style: labelStyle),
              ),
            ),
        ],
      ),
    );

    final gridlines = [
      for (final h in hours)
        Positioned(
          top: _height(h - start),
          left: 0,
          right: 0,
          child: Divider(height: 1, color: lineColor),
        ),
    ];

    List<Widget> meetingBoxes(int day) => [
      for (final (i, event) in all.indexed)
        for (final m in event.meetings)
          if (m.day == day)
            Positioned(
              // Top at the start time; height is the meeting's length.
              top: _height(m.startMinutes - start),
              height: _height(m.endMinutes - m.startMinutes),
              left: _boxInset,
              right: _boxInset,
              child: _MeetingBox(
                label: event.label,
                meeting: m,
                // Wraps around once there are more events than colors.
                color: colors[i % colors.length],
                onRemove: event.onRemove,
              ),
            ),
    ];

    // One day: its name, then gridlines with that day's meetings on top.
    Widget dayColumn(int day, double width) {
      final header = SizedBox(
        height: _headerHeight,
        child: Center(child: Text(weekdays[day - 1], style: labelStyle)),
      );
      final grid = SizedBox(
        height: gridHeight,
        child: Stack(children: [...gridlines, ...meetingBoxes(day)]),
      );
      return Container(
        width: width,
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: lineColor)),
        ),
        child: Column(children: [header, grid]),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        // Days share the width left of the gutter equally, but never get
        // narrower than [_minDayWidth]; past that the row scrolls.
        final dayWidth = math.max(
          _minDayWidth,
          (constraints.maxWidth - _gutterWidth) / _days.length,
        );
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              gutter,
              for (final day in _days) dayColumn(day, dayWidth),
            ],
          ),
        );
      },
    );
  }
}

class _MeetingBox extends StatelessWidget {
  const _MeetingBox({
    required this.label,
    required this.meeting,
    required this.color,
    this.onRemove,
  });

  final String label;
  final Meeting meeting;
  final Color color;
  final VoidCallback? onRemove;

  static const _radius = 6.0;
  static const _fillAlpha = 0.15;
  static const _removeIconSize = 12.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = calendarTextStyle(context).copyWith(color: color);
    final onRemove = this.onRemove;

    // Opaque, so gridlines don't show through the box.
    final fill = Color.alphaBlend(
      color.withValues(alpha: _fillAlpha),
      theme.colorScheme.surface,
    );

    final title = Padding(
      // Leaves room for the remove button.
      padding: EdgeInsets.only(right: onRemove == null ? 0 : _removeIconSize),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: style.copyWith(fontWeight: FontWeight.w600),
      ),
    );
    final time = Text(
      '${formatTime(meeting.startMinutes)}-${formatTime(meeting.endMinutes)}',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
    final removeButton = onRemove == null
        ? null
        : Positioned(
            top: 0,
            right: 0,
            child: Tooltip(
              message: context.l10n.removeFromClassProfile,
              child: InkWell(
                onTap: onRemove,
                child: Icon(LucideIcons.x, size: _removeIconSize, color: color),
              ),
            ),
          );

    return Container(
      clipBehavior: Clip.antiAlias,
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.xs,
        vertical: WeekCalendar._boxInset,
      ),
      decoration: BoxDecoration(
        color: fill,
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(_radius),
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [title, time],
          ),
          ?removeButton,
        ],
      ),
    );
  }
}

/// Small, tight text for the calendar's labels and boxes. Material's label
/// styles add letter spacing that reads too wide at this size.
TextStyle calendarTextStyle(BuildContext context) =>
    (Theme.of(context).textTheme.bodySmall ?? const TextStyle()).copyWith(
      fontSize: _calendarFontSize,
      height: _calendarLineHeight,
      letterSpacing: 0,
    );

/// About the Solid calendar's 0.65rem, with its `leading-tight`.
const _calendarFontSize = 11.0;
const _calendarLineHeight = 1.25;

/// Minutes since midnight as a 12-hour time: "1:30pm", or "9am" on the hour.
String formatTime(int minutes) {
  final h24 = minutes ~/ WeekCalendar._hour;
  final m = minutes % WeekCalendar._hour;
  final period = h24 >= 12 ? 'pm' : 'am';
  final h12 = h24 % 12 == 0 ? 12 : h24 % 12;
  return m == 0 ? '$h12$period' : '$h12:${m.toString().padLeft(2, '0')}$period';
}
