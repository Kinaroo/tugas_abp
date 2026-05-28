import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../core/result.dart';
import '../data/local/local_cache.dart';
import '../data/models/attendance.dart';
import '../data/models/factory_site.dart';
import '../data/services/attendance_service.dart';
import '../data/services/face_service.dart';
import '../data/services/storage_service.dart';

class AttendanceProvider extends ChangeNotifier {
  AttendanceProvider({
    required AttendanceService attendanceService,
    required StorageService storageService,
    required FaceService faceService,
    required LocalCache cache,
  })  : _attendance = attendanceService,
        _storage = storageService,
        _face = faceService,
        _cache = cache;

  final AttendanceService _attendance;
  final StorageService _storage;
  final FaceService _face;
  final LocalCache _cache;

  List<Attendance> _today = const [];
  StreamSubscription? _todaySub;
  FactorySite? _factory;
  bool _processing = false;
  String? _lastError;

  List<Attendance> get today => _today;
  FactorySite? get factory => _factory;
  bool get processing => _processing;
  String? get lastError => _lastError;

  Attendance? get latestToday => _today.isEmpty ? null : _today.last;

  AttendanceType get expectedNext {
    if (latestToday == null) return AttendanceType.clockIn;
    return latestToday!.type == AttendanceType.clockIn
        ? AttendanceType.clockOut
        : AttendanceType.clockIn;
  }

  void watchToday(String employeeId) {
    _todaySub?.cancel();
    _todaySub = _attendance.todayStream(employeeId).listen((items) {
      _today = items;
      _cache.cacheRecentAttendance(employeeId, items);
      notifyListeners();
    });
  }

  Future<Result<FactorySite>> loadFactory(String factoryId) async {
    final res = await _attendance.getFactory(factoryId);
    if (res is Ok<FactorySite>) {
      _factory = res.value;
      notifyListeners();
    }
    return res;
  }

  Stream<List<Attendance>> history(
    String employeeId, {
    DateTime? from,
    DateTime? to,
    AttendanceType? type,
  }) =>
      _attendance.historyStream(employeeId, from: from, to: to, type: type);

  Future<Result<String>> submitClock({
    required String employeeId,
    required String factoryId,
    required AttendanceType type,
    required double lat,
    required double lng,
    required double distanceMeters,
    required File selfie,
  }) async {
    _processing = true;
    _lastError = null;
    notifyListeners();
    try {
      final face = await _face.analyze(selfie);
      if (face is Err<FaceAnalysis>) {
        _lastError = face.failure.message;
        return Err<String>(face.failure);
      }
      final analysis = (face as Ok<FaceAnalysis>).value;
      final upload = await _storage.uploadSelfie(employeeId: employeeId, file: selfie);
      if (upload is Err<String>) {
        _lastError = upload.failure.message;
        return upload;
      }
      final selfieUrl = (upload as Ok<String>).value;
      final att = Attendance(
        id: '',
        employeeId: employeeId,
        factoryId: factoryId,
        type: type,
        timestamp: DateTime.now(),
        lat: lat,
        lng: lng,
        distanceMeters: distanceMeters,
        selfieUrl: selfieUrl,
        faceConfidence: analysis.confidence,
        status: AttendanceStatus.verified,
      );
      final saved = await _attendance.createAttendance(att);
      if (saved is Err<String>) _lastError = saved.failure.message;
      return saved;
    } finally {
      _processing = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _todaySub?.cancel();
    super.dispose();
  }
}
