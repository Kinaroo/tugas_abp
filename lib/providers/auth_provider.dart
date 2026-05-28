import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../core/result.dart';
import '../data/local/local_cache.dart';
import '../data/models/employee.dart';
import '../data/services/auth_service.dart';
import '../data/services/notification_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({
    required AuthService authService,
    required NotificationService notificationService,
    required LocalCache cache,
  })  : _auth = authService,
        _notifications = notificationService,
        _cache = cache {
    _sub = _auth.authStateChanges().listen(_onAuthChanged);
  }

  final AuthService _auth;
  final NotificationService _notifications;
  final LocalCache _cache;
  StreamSubscription? _sub;

  Employee? _employee;
  bool _loading = false;
  String? _error;
  bool _bootstrapped = false;

  Employee? get employee => _employee;
  bool get isAuthenticated => _employee != null;
  bool get isAdmin => _employee?.isAdmin ?? false;
  bool get loading => _loading;
  String? get error => _error;
  bool get bootstrapped => _bootstrapped;

  Future<void> _onAuthChanged(User? user) async {
    if (user == null) {
      _employee = null;
      _bootstrapped = true;
      notifyListeners();
      return;
    }
    final cached = _cache.readEmployee(user.uid);
    if (cached != null) {
      _employee = cached;
      notifyListeners();
    }
    final res = await _auth.loadEmployee(user.uid);
    if (res is Ok<Employee>) {
      _employee = res.value;
      await _cache.cacheEmployee(res.value);
      await _notifications.init(res.value.id);
    }
    _bootstrapped = true;
    notifyListeners();
  }

  Future<bool> signIn({required String nik, required String password}) async {
    _loading = true;
    _error = null;
    notifyListeners();
    final res = await _auth.signInWithNik(nik: nik, password: password);
    _loading = false;
    if (res is Ok<Employee>) {
      _employee = res.value;
      await _cache.cacheEmployee(res.value);
      await _notifications.init(res.value.id);
      notifyListeners();
      return true;
    }
    _error = (res as Err<Employee>).failure.message;
    notifyListeners();
    return false;
  }

  Future<void> signOut() async {
    await _auth.signOut();
    _employee = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
