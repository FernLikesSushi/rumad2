import 'package:flutter/foundation.dart';
import 'package:flutter_map/flutter_map.dart' as fm;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:latlong2/latlong.dart' as map_latlong;
import 'package:platform_maps_flutter/platform_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class MapPin {
  const MapPin({required this.id, required this.location, this.label});

  final String id;
  final LatLng location;
  final String? label;
}

class MapView extends StatelessWidget {
  const MapView({
    super.key,
    required this.center,
    required this.pins,
    this.zoom = 19,
  });

  final LatLng center;
  final List<MapPin> pins;
  final double zoom;

  @override
  Widget build(BuildContext context) {
    final platform = Theme.of(context).platform;
    final isMobile =
        !kIsWeb &&
        (platform == TargetPlatform.android || platform == TargetPlatform.iOS);

    if (isMobile) {
      return PlatformMap(
        initialCameraPosition: CameraPosition(target: center, zoom: zoom),
        markers: {
          for (final pin in pins)
            Marker(markerId: MarkerId(pin.id), position: pin.location),
        },
      );
    }

    return fm.FlutterMap(
      options: fm.MapOptions(
        initialCenter: _toMapLatLng(center),
        initialZoom: zoom,
        maxZoom: 19,
      ),
      children: [
        fm.TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'me.fern.rumad2',
        ),
        fm.MarkerLayer(
          markers: [
            for (final pin in pins)
              fm.Marker(
                point: _toMapLatLng(pin.location),
                width: 40,
                height: 40,
                alignment: Alignment.bottomCenter,
                child: Tooltip(
                  message: pin.label ?? pin.id,
                  child: Icon(
                    LucideIcons.mapPin,
                    color: Theme.of(context).colorScheme.primary,
                    size: 32,
                  ),
                ),
              ),
          ],
        ),
        fm.RichAttributionWidget(
          attributions: [
            fm.TextSourceAttribution(
              '© OpenStreetMap contributors',
              onTap: () => launchUrl(
                Uri.parse('https://www.openstreetmap.org/copyright'),
                mode: LaunchMode.externalApplication,
              ),
            ),
          ],
        ),
      ],
    );
  }

  map_latlong.LatLng _toMapLatLng(LatLng location) =>
      map_latlong.LatLng(location.latitude, location.longitude);
}
