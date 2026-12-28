import 'package:flutter/widgets.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../labels.dart';
import '../models.dart';

/// Green markers are live drivers; blue ones are usual stops.
class DriverMap extends StatelessWidget {
  const DriverMap({
    super.key,
    required this.drivers,
    required this.stops,
    required this.center,
    required this.onTap,
  });
  final List<Driver> drivers;
  final Map<String, Stop> stops;
  final GeoPoint center;
  final void Function(Driver) onTap;

  @override
  Widget build(BuildContext context) => GoogleMap(
    initialCameraPosition: CameraPosition(
      target: LatLng(center.lat, center.lng),
      zoom: 14,
    ),
    markers: {
      for (final d in drivers)
        if (d.livePosition ?? stops[d.stopId]?.position case final at?)
          Marker(
            markerId: MarkerId(d.id),
            position: LatLng(at.lat, at.lng),
            icon: BitmapDescriptor.defaultMarkerWithHue(
              d.isLive ? BitmapDescriptor.hueGreen : BitmapDescriptor.hueAzure,
            ),
            infoWindow: InfoWindow(
              title: d.name,
              snippet: context.availability(d, stops),
              onTap: () => onTap(d),
            ),
          ),
    },
  );
}
