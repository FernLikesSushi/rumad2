import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platform_maps_flutter/platform_maps_flutter.dart';
import 'package:rumad2_ui/components/layout.dart';
import 'package:rumad2_ui/components/map_view.dart';
import 'package:rumad2_ui/components/page_app_bar.dart';
import 'package:rumad2_ui/l10n/l10n.dart';
import 'package:rumad2_ui/models/campus_map.dart';
import 'package:rumad2_ui/router/router.dart';
import 'package:url_launcher/url_launcher.dart';

/// System monospace fonts, per OS. `monospace` as the final fallback goes
/// through Flutter's generic resolver (often an ugly Courier), so putting
/// the OS's own good mono first makes each platform pick its pretty one.
const _monoFallback = [
  'Menlo',
  'Consolas',
  'Segoe UI Mono',
  'Ubuntu Mono',
  'DejaVu Sans Mono',
  'Liberation Mono',
  'Roboto Mono',
  'monospace',
];
const _monoFamily = 'SF Mono';

bool get _isMobilePlatform =>
    defaultTargetPlatform == TargetPlatform.android ||
    defaultTargetPlatform == TargetPlatform.iOS;

class MapPage extends StatefulWidget {
  const new({super.key, this.searchRoom});

  final String? searchRoom;

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  static final _roomCodePattern = RegExp(r'^([A-Za-z]+(?:-\d+)?)');
  static const _searchDebounce = Duration(milliseconds: 400);
  late final TextEditingController _searchController;
  Timer? _searchDebounceTimer;

  String? get _roomCode {
    final match = _roomCodePattern.firstMatch(widget.searchRoom?.trim() ?? '');
    return match?.group(1)?.toUpperCase();
  }

  RoomData? get _room {
    final code = _roomCode;
    return code == null ? null : roomCodes[code];
  }

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.searchRoom ?? '');
  }

  @override
  void didUpdateWidget(covariant MapPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.searchRoom != oldWidget.searchRoom) {
      _searchController.text = widget.searchRoom ?? '';
    }
  }

  @override
  void dispose() {
    _searchDebounceTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _search() {
    _searchDebounceTimer?.cancel();
    final room = _searchController.text.trim();
    if (room.isNotEmpty) context.go(Routes.mapRoom(room));
  }

  /// Schedules [_search] once the user pauses typing, so navigation doesn't
  /// fire on every keystroke.
  void _scheduleSearch() {
    _searchDebounceTimer?.cancel();
    _searchDebounceTimer = Timer(_searchDebounce, _search);
  }

  Future<void> _showRoomList() async {
    final code = await showDialog<String>(
      context: context,
      builder: (context) => _RoomCodeDialog(currentCode: _roomCode),
    );
    if (code != null && mounted) context.replace(Routes.mapRoom(code));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final room = _room;
    return Scaffold(
      appBar: PageAppBar(title: l10n.navMap),
      body: Padding(
        padding: const EdgeInsets.all(Spacing.md),
        child: Column(
          children: [
            _searchControls(l10n),
            ?_roomName(room),
            const SizedBox(height: Spacing.sm),
            _mapView(room?.location),
            ?_externalMapButtons(l10n, room),
          ],
        ),
      ),
    );
  }

  Widget? _roomName(RoomData? room) => room == null
      ? null
      : Padding(
          padding: const EdgeInsets.only(top: Spacing.sm),
          child: Text(room.name),
        );

  Widget _mapView(LatLng? location) => Expanded(
    child: location == null
        ? const Center(child: Text('No location available'))
        : MapView(
            key: ValueKey(_roomCode),
            center: location,
            pins: [
              for (final entry in roomCodes.entries)
                if (entry.value.location case final pinLocation?)
                  MapPin(
                    id: entry.key,
                    location: pinLocation,
                    label: '${entry.key} · ${entry.value.name}',
                  ),
            ],
          ),
  );

  Widget? _externalMapButtons(AppLocalizations l10n, RoomData? room) {
    if (!_isMobilePlatform || room?.location == null) return null;
    final urls = _ExternalMapUrls.fromRoom(
      location: room!.location!,
      name: room.name,
    );
    return Padding(
      padding: const EdgeInsets.only(top: Spacing.sm),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: Spacing.sm,
        children: [
          _ExternalMapButton(label: l10n.openInMapsGoogle, url: urls.google),
          _ExternalMapButton(label: l10n.openInMapsApple, url: urls.apple),
          _ExternalMapButton(label: l10n.openInMapsWaze, url: urls.waze),
        ],
      ),
    );
  }

  Widget _searchControls(AppLocalizations l10n) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: ContentWidth.page),
      child: Row(
        spacing: Spacing.xs,
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              textCapitalization: TextCapitalization.characters,
              autocorrect: false,
              enableSuggestions: false,
              textInputAction: TextInputAction.search,
              onChanged: (_) => _scheduleSearch(),
              onSubmitted: (_) => _search(),
              decoration: InputDecoration(
                hintText: l10n.roomCodePlaceholder,
                border: const OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ),
          IconButton(
            tooltip: l10n.roomCodePlaceholder,
            onPressed: _search,
            icon: const Icon(LucideIcons.search),
          ),
          IconButton(
            tooltip: l10n.roomCodeListButton,
            onPressed: _showRoomList,
            icon: const Icon(LucideIcons.list),
          ),
        ],
      ),
    ),
  );
}

class _ExternalMapUrls {
  const _ExternalMapUrls({
    required this.google,
    required this.apple,
    required this.waze,
  });

  factory _ExternalMapUrls.fromRoom({
    required LatLng location,
    required String name,
  }) {
    final coordinates = '${location.latitude},${location.longitude}';
    return _ExternalMapUrls(
      google: Uri.parse(
        'https://www.google.com/maps/dir/?api=1&destination=$coordinates&travelmode=walking',
      ),
      apple: Uri.parse(
        'https://maps.apple.com/?daddr=$coordinates&dirflg=w&q=${Uri.encodeComponent(name)}',
      ),
      waze: Uri.parse('https://waze.com/ul?ll=$coordinates&navigate=yes'),
    );
  }

  final Uri google;
  final Uri apple;
  final Uri waze;
}

class _ExternalMapButton extends StatelessWidget {
  const _ExternalMapButton({required this.label, required this.url});

  final String label;
  final Uri url;

  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: () => launchUrl(url, mode: LaunchMode.externalApplication),
    child: Text(label),
  );
}

class _RoomCodeDialog extends StatelessWidget {
  const _RoomCodeDialog({required this.currentCode});

  final String? currentCode;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final size = MediaQuery.sizeOf(context);
    return Dialog(
      backgroundColor: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: SizedBox(
        width: math.min(size.width * 0.9, 900),
        height: math.min(size.height * 0.88, 680),
        child: Padding(
          padding: const EdgeInsets.all(Spacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _titleBar(context),
              const SizedBox(height: Spacing.sm),
              Expanded(child: _roomGrid()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _titleBar(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(
          child: Text(
            context.l10n.roomCodeListTitle,
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        IconButton(
          tooltip: context.l10n.close,
          onPressed: () => Navigator.pop(context),
          icon: const Icon(LucideIcons.x),
        ),
      ],
    );
  }

  Widget _roomGrid() {
    final entries = roomCodes.entries.toList(growable: false);
    return GridView.builder(
      itemCount: entries.length,
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 320,
        mainAxisExtent: 36,
        crossAxisSpacing: Spacing.md,
      ),
      itemBuilder: (context, index) {
        final entry = entries[index];
        return _RoomTile(
          code: entry.key,
          name: entry.value.name,
          selected: entry.key == currentCode,
        );
      },
    );
  }
}

class _RoomTile extends StatelessWidget {
  const _RoomTile({
    required this.code,
    required this.name,
    required this.selected,
  });

  final String code;
  final String name;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final foreground = selected ? colors.primary : null;
    return Material(
      color: selected ? colors.surfaceContainerHighest : Colors.transparent,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        hoverColor: colors.surfaceContainerHigh,
        onTap: () => Navigator.pop(context, code),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Spacing.sm),
          child: Row(
            spacing: Spacing.sm,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                code,
                style: TextStyle(
                  fontFamily: _monoFamily,
                  fontFamilyFallback: _monoFallback,
                  fontWeight: FontWeight.w700,
                  color: foreground,
                ),
              ),
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(
                    color: foreground ?? colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
