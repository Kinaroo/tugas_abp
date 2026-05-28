import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../core/result.dart';
import '../data/services/location_service.dart';

class LocationProvider extends ChangeNotifier {
  LocationProvider(this._service);
  final LocationService _service;

  Position? _position;
  double? _distanceMeters;
  bool _insideRadius = false;
  String? _error;
  StreamSubscription<Position>? _sub;

  Position? get position => _position;
  double? get distanceMeters => _distanceMeters;
  bool get insideRadius => _insideRadius;
  String? get error => _error;

  Future<void> start({
    required double centerLat,
    required double centerLng,
    required double radiusMeters,
  }) async {
    final initial = await _service.getCurrentPosition();
    if (initial is Err<Position>) {
      _error = initial.failure.message;
      notifyListeners();
      return;
    }
    _updateFrom((initial as Ok<Position>).value, centerLat, centerLng, radiusMeters);
    _sub?.cancel();
    _sub = _service.positionStream().listen((pos) {
      _updateFrom(pos, centerLat, centerLng, radiusMeters);
    });
  }

  void _updateFrom(Position pos, double lat, double lng, double radius) {
    final check = _service.checkGeofence(
      position: pos,
      centerLat: lat,
      centerLng: lng,
      radiusMeters: radius,
    );
    _position = check.position;
    _distanceMeters = check.distanceMeters;
    _insideRadius = check.insideRadius;
    _error = null;
    notifyListeners();
  }

  void stop() {
    _sub?.cancel();
    _sub = null;
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
