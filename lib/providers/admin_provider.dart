import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/result.dart';
import '../data/models/attendance.dart';
import '../data/models/employee.dart';
import '../data/services/admin_service.dart';

class AdminProvider extends ChangeNotifier {
  AdminProvider(this._service);
  final AdminService _service;

  List<Attendance> _today = const [];
  List<Employee> _employees = const [];
  List<DailyKpi> _trend = const [];
  String _search = '';
  String? _filterFactory;
  bool _exporting = false;
  String? _exportError;

  StreamSubscription? _attSub;
  StreamSubscription? _empSub;

  List<Attendance> get todayAttendance => _today;
  List<Employee> get employees {
    return _employees.where((e) {
      final matchSearch = _search.isEmpty ||
          e.name.toLowerCase().contains(_search.toLowerCase()) ||
          e.nik.contains(_search);
      final matchFactory = _filterFactory == null || e.factoryId == _filterFactory;
      return matchSearch && matchFactory;
    }).toList();
  }

  List<DailyKpi> get weeklyTrend => _trend;
  bool get exporting => _exporting;
  String? get exportError => _exportError;

  int get totalCheckInsToday =>
      _today.where((a) => a.type == AttendanceType.clockIn).length;
  int get totalCheckOutsToday =>
      _today.where((a) => a.type == AttendanceType.clockOut).length;
  int get onSiteCount {
    final byEmp = <String, Attendance>{};
    for (final a in _today) {
      byEmp[a.employeeId] = a;
    }
    return byEmp.values.where((a) => a.type == AttendanceType.clockIn).length;
  }

  void watch() {
    _attSub?.cancel();
    _attSub = _service.todayAttendanceStream().listen((items) {
      _today = items;
      notifyListeners();
    });
    _empSub?.cancel();
    _empSub = _service.employeesStream().listen((list) {
      _employees = list;
      notifyListeners();
    });
    refreshTrend();
  }

  Future<void> refreshTrend() async {
    _trend = await _service.weeklyTrend();
    notifyListeners();
  }

  set search(String value) {
    _search = value;
    notifyListeners();
  }

  set filterFactory(String? value) {
    _filterFactory = value;
    notifyListeners();
  }

  Future<void> exportCsv(DateTime from, DateTime to) async {
    _exporting = true;
    _exportError = null;
    notifyListeners();
    final res = await _service.exportCsv(from: from, to: to);
    if (res is Err<String>) {
      _exportError = res.failure.message;
    }
    _exporting = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _attSub?.cancel();
    _empSub?.cancel();
    super.dispose();
  }
}
