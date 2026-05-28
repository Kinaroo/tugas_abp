import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/failures.dart';
import '../../core/result.dart';
import '../../core/utils/date_format.dart';
import '../models/attendance.dart';
import '../models/employee.dart';

class DailyKpi {
  const DailyKpi({
    required this.date,
    required this.checkIns,
    required this.checkOuts,
  });
  final DateTime date;
  final int checkIns;
  final int checkOuts;
}

class AdminService {
  AdminService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Stream<List<Attendance>> todayAttendanceStream() {
    final now = DateTime.now();
    return _firestore
        .collection('attendance')
        .where('timestamp', isGreaterThanOrEqualTo: startOfDay(now))
        .where('timestamp', isLessThanOrEqualTo: endOfDay(now))
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) {
              final raw = Map<String, dynamic>.from(d.data());
              final ts = raw['timestamp'];
              return Attendance.fromMap(d.id, {
                ...raw,
                'timestamp': ts is Timestamp ? ts.toDate() : DateTime.now(),
              });
            }).toList());
  }

  Stream<List<Employee>> employeesStream() {
    return _firestore.collection('employees').snapshots().map(
          (s) => s.docs
              .map((d) => Employee.fromMap(d.id, Map<String, dynamic>.from(d.data())))
              .toList(),
        );
  }

  Future<List<DailyKpi>> weeklyTrend() async {
    final now = DateTime.now();
    final from = startOfDay(now.subtract(const Duration(days: 6)));
    final snap = await _firestore
        .collection('attendance')
        .where('timestamp', isGreaterThanOrEqualTo: from)
        .get();
    final byDay = <DateTime, List<Attendance>>{};
    for (final d in snap.docs) {
      final raw = Map<String, dynamic>.from(d.data());
      final ts = raw['timestamp'];
      final a = Attendance.fromMap(d.id, {
        ...raw,
        'timestamp': ts is Timestamp ? ts.toDate() : DateTime.now(),
      });
      final key = startOfDay(a.timestamp);
      byDay.putIfAbsent(key, () => []).add(a);
    }
    return List.generate(7, (i) {
      final day = startOfDay(now.subtract(Duration(days: 6 - i)));
      final list = byDay[day] ?? const [];
      return DailyKpi(
        date: day,
        checkIns: list.where((a) => a.type == AttendanceType.clockIn).length,
        checkOuts: list.where((a) => a.type == AttendanceType.clockOut).length,
      );
    });
  }

  Future<Result<String>> exportCsv({
    required DateTime from,
    required DateTime to,
  }) async {
    try {
      final snap = await _firestore
          .collection('attendance')
          .where('timestamp', isGreaterThanOrEqualTo: from)
          .where('timestamp', isLessThanOrEqualTo: to)
          .orderBy('timestamp')
          .get();
      final rows = <List<dynamic>>[
        ['Employee ID', 'Type', 'Timestamp', 'Lat', 'Lng', 'Distance (m)', 'Status'],
      ];
      for (final d in snap.docs) {
        final r = Map<String, dynamic>.from(d.data());
        final ts = r['timestamp'];
        final dt = ts is Timestamp ? ts.toDate() : DateTime.now();
        rows.add([
          r['employeeId'] ?? '',
          r['type'] ?? '',
          dt.toIso8601String(),
          r['lat'] ?? '',
          r['lng'] ?? '',
          r['distanceMeters'] ?? '',
          r['status'] ?? '',
        ]);
      }
      final csv = const ListToCsvConverter().convert(rows);
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/attendance_${DateTime.now().millisecondsSinceEpoch}.csv');
      await file.writeAsString(csv);
      await Share.shareXFiles([XFile(file.path)], text: 'Attendance export');
      return Ok(file.path);
    } catch (e) {
      return Err(NetworkFailure(e.toString()));
    }
  }
}
