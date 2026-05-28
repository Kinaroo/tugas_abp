import 'package:hive_flutter/hive_flutter.dart';

import '../models/attendance.dart';
import '../models/employee.dart';

class LocalCache {
  static const _profileBox = 'profile_cache';
  static const _attendanceBox = 'attendance_cache';
  static const _settingsBox = 'settings';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox<Map>(_profileBox);
    await Hive.openBox<Map>(_attendanceBox);
    await Hive.openBox(_settingsBox);
  }

  Box<Map> get _profile => Hive.box<Map>(_profileBox);
  Box<Map> get _attendance => Hive.box<Map>(_attendanceBox);
  Box get _settings => Hive.box(_settingsBox);

  Future<void> cacheEmployee(Employee e) async {
    await _profile.put(e.id, {
      'id': e.id,
      'nik': e.nik,
      'name': e.name,
      'email': e.email,
      'role': e.role,
      'factoryId': e.factoryId,
      'photoUrl': e.photoUrl,
    });
  }

  Employee? readEmployee(String id) {
    final raw = _profile.get(id);
    if (raw == null) return null;
    return Employee.fromMap(id, Map<String, dynamic>.from(raw));
  }

  Future<void> cacheRecentAttendance(String employeeId, List<Attendance> items) async {
    await _attendance.put(employeeId, {
      'items': items
          .map((a) => {
                'id': a.id,
                ...a.toMap(),
                'timestamp': a.timestamp.toIso8601String(),
              })
          .toList(),
    });
  }

  List<Attendance> readRecentAttendance(String employeeId) {
    final raw = _attendance.get(employeeId);
    if (raw == null) return const [];
    final items = (raw['items'] as List?) ?? const [];
    return items
        .whereType<Map>()
        .map((m) {
          final map = Map<String, dynamic>.from(m);
          final ts = map['timestamp'];
          return Attendance.fromMap(
            map['id'] as String? ?? '',
            {
              ...map,
              'timestamp': ts is String ? DateTime.tryParse(ts) ?? DateTime.now() : DateTime.now(),
            },
          );
        })
        .toList();
  }

  String? readThemeMode() => _settings.get('themeMode') as String?;
  Future<void> writeThemeMode(String mode) => _settings.put('themeMode', mode);

  String? readLocale() => _settings.get('locale') as String?;
  Future<void> writeLocale(String code) => _settings.put('locale', code);
}
