import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../data/models/attendance.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/attendance_provider.dart';
import '../../providers/location_provider.dart';
import '../../widgets/primary_button.dart';

class GpsValidationScreen extends StatefulWidget {
  const GpsValidationScreen({required this.type, super.key});

  final AttendanceType type;

  @override
  State<GpsValidationScreen> createState() => _GpsValidationScreenState();
}

class _GpsValidationScreenState extends State<GpsValidationScreen> {
  GoogleMapController? _mapController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final factory = context.read<AttendanceProvider>().factory;
      if (factory != null) {
        await context.read<LocationProvider>().start(
              centerLat: factory.centerLat,
              centerLng: factory.centerLng,
              radiusMeters: factory.radiusMeters,
            );
      }
    });
  }

  @override
  void dispose() {
    context.read<LocationProvider>().stop();
    _mapController?.dispose();
    super.dispose();
  }

  void _continue() {
    final loc = context.read<LocationProvider>();
    final pos = loc.position;
    if (pos == null || !loc.insideRadius) return;
    context.push(
      '${AppRoutes.selfieCapture}?type=${widget.type.value}'
      '&lat=${pos.latitude}&lng=${pos.longitude}'
      '&dist=${loc.distanceMeters ?? 0}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final location = context.watch<LocationProvider>();
    final factory = context.watch<AttendanceProvider>().factory;
    final pos = location.position;
    final inside = location.insideRadius;
    final distance = location.distanceMeters;

    return Scaffold(
      appBar: AppBar(title: Text(l.gpsTitle)),
      body: Column(
        children: [
          Expanded(
            child: factory == null
                ? const Center(child: CircularProgressIndicator())
                : GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: LatLng(factory.centerLat, factory.centerLng),
                      zoom: 17,
                    ),
                    myLocationEnabled: true,
                    myLocationButtonEnabled: true,
                    onMapCreated: (c) => _mapController = c,
                    circles: {
                      Circle(
                        circleId: const CircleId('geofence'),
                        center: LatLng(factory.centerLat, factory.centerLng),
                        radius: factory.radiusMeters,
                        strokeWidth: 2,
                        strokeColor: AppColors.safetyOrange,
                        fillColor: AppColors.safetyOrange.withValues(alpha: 0.15),
                      ),
                    },
                    markers: {
                      Marker(
                        markerId: const MarkerId('factory'),
                        position: LatLng(factory.centerLat, factory.centerLng),
                      ),
                      if (pos != null)
                        Marker(
                          markerId: const MarkerId('me'),
                          position: LatLng(pos.latitude, pos.longitude),
                          icon: BitmapDescriptor.defaultMarkerWithHue(
                            BitmapDescriptor.hueAzure,
                          ),
                        ),
                    },
                  ),
          ),
          Container(
            color: Theme.of(context).cardColor,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      inside ? Icons.check_circle : Icons.warning_amber,
                      color: inside ? AppColors.success : AppColors.warning,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        inside
                            ? l.gpsInsideRadius
                            : l.gpsOutsideRadius(
                                distance?.toStringAsFixed(0) ?? '—',
                              ),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                PrimaryButton(
                  label: l.gpsContinue,
                  onPressed: inside ? _continue : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
