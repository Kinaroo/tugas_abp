import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/result.dart';
import '../../data/models/attendance.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/attendance_provider.dart';
import '../../providers/auth_provider.dart';

class SelfieCaptureScreen extends StatefulWidget {
  const SelfieCaptureScreen({
    required this.type,
    required this.lat,
    required this.lng,
    required this.distanceMeters,
    super.key,
  });

  final AttendanceType type;
  final double lat;
  final double lng;
  final double distanceMeters;

  @override
  State<SelfieCaptureScreen> createState() => _SelfieCaptureScreenState();
}

class _SelfieCaptureScreenState extends State<SelfieCaptureScreen> {
  CameraController? _controller;
  bool _initializing = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _setupCamera();
  }

  Future<void> _setupCamera() async {
    try {
      final cameras = await availableCameras();
      final front = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );
      _controller = CameraController(
        front,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      await _controller!.initialize();
      if (mounted) setState(() => _initializing = false);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Camera error: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _capture() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized || _busy) return;
    final emp = context.read<AuthProvider>().employee;
    final attendance = context.read<AttendanceProvider>();
    if (emp == null) return;
    setState(() => _busy = true);
    try {
      final shot = await controller.takePicture();
      final file = File(shot.path);
      final res = await attendance.submitClock(
        employeeId: emp.id,
        factoryId: emp.factoryId,
        type: widget.type,
        lat: widget.lat,
        lng: widget.lng,
        distanceMeters: widget.distanceMeters,
        selfie: file,
      );
      if (!mounted) return;
      if (res is Ok<String>) {
        context.go(AppRoutes.faceSuccess);
      } else {
        final msg = (res as Err<String>).failure.message;
        context.go('${AppRoutes.faceFailure}?message=${Uri.encodeComponent(msg)}');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.selfieTitle)),
      body: _initializing || _controller == null
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              fit: StackFit.expand,
              children: [
                CameraPreview(_controller!),
                Center(
                  child: Container(
                    width: 260,
                    height: 320,
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.safetyOrange, width: 3),
                      borderRadius: BorderRadius.circular(160),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.8),
                        ],
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l.selfieHint,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white),
                        ),
                        const SizedBox(height: 16),
                        FloatingActionButton.large(
                          backgroundColor: AppColors.safetyOrange,
                          onPressed: _busy ? null : _capture,
                          child: _busy
                              ? const CircularProgressIndicator(color: Colors.white)
                              : const Icon(Icons.camera_alt, color: Colors.white, size: 32),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
