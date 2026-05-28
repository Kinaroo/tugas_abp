import 'package:geolocator/geolocator.dart';

import '../../core/failures.dart';
import '../../core/result.dart';
import '../../core/utils/haversine.dart';

class GeoCheck {
  const GeoCheck({
    required this.position,
    required this.distanceMeters,
    required this.insideRadius,
  });
  final Position position;
  final double distanceMeters;
  final bool insideRadius;
}

class LocationService {
  Stream<Position> positionStream() => Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 5,
        ),
      );

  Future<Result<Position>> getCurrentPosition() async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        return const Err(PermissionFailure('Location services are disabled.'));
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        return const Err(PermissionFailure('Location permission denied.'));
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      return Ok(pos);
    } catch (e) {
      return Err(PermissionFailure(e.toString()));
    }
  }

  GeoCheck checkGeofence({
    required Position position,
    required double centerLat,
    required double centerLng,
    required double radiusMeters,
  }) {
    final d = haversineMeters(
      position.latitude,
      position.longitude,
      centerLat,
      centerLng,
    );
    return GeoCheck(
      position: position,
      distanceMeters: d,
      insideRadius: d <= radiusMeters,
    );
  }
}
