import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/constants.dart';
import '../data/models/attendance.dart';
import '../features/admin/admin_dashboard_screen.dart';
import '../features/attendance/face_failure_screen.dart';
import '../features/attendance/face_success_screen.dart';
import '../features/attendance/gps_validation_screen.dart';
import '../features/attendance/history_screen.dart';
import '../features/attendance/selfie_capture_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/splash/splash_screen.dart';
import '../providers/auth_provider.dart';

class AppRouter {
  AppRouter._();

  static GoRouter create(AuthProvider auth) {
    return GoRouter(
      initialLocation: AppRoutes.splash,
      refreshListenable: auth,
      redirect: (context, state) {
        if (!auth.bootstrapped) {
          return state.matchedLocation == AppRoutes.splash
              ? null
              : AppRoutes.splash;
        }
        final loggedIn = auth.isAuthenticated;
        final loc = state.matchedLocation;
        if (!loggedIn && loc != AppRoutes.login) {
          return AppRoutes.login;
        }
        if (loggedIn && (loc == AppRoutes.login || loc == AppRoutes.splash)) {
          return AppRoutes.dashboard;
        }
        if (loc == AppRoutes.admin && !auth.isAdmin) {
          return AppRoutes.dashboard;
        }
        return null;
      },
      routes: [
        GoRoute(
          path: AppRoutes.splash,
          builder: (_, _) => const SplashScreen(),
        ),
        GoRoute(
          path: AppRoutes.login,
          builder: (_, _) => const LoginScreen(),
        ),
        GoRoute(
          path: AppRoutes.dashboard,
          builder: (_, _) => const DashboardScreen(),
        ),
        GoRoute(
          path: AppRoutes.gpsValidation,
          builder: (context, state) {
            final type = _parseType(state.uri.queryParameters['type']);
            return GpsValidationScreen(type: type);
          },
        ),
        GoRoute(
          path: AppRoutes.selfieCapture,
          builder: (context, state) {
            final type = _parseType(state.uri.queryParameters['type']);
            final lat = double.tryParse(state.uri.queryParameters['lat'] ?? '');
            final lng = double.tryParse(state.uri.queryParameters['lng'] ?? '');
            final dist = double.tryParse(state.uri.queryParameters['dist'] ?? '');
            return SelfieCaptureScreen(
              type: type,
              lat: lat ?? 0,
              lng: lng ?? 0,
              distanceMeters: dist ?? 0,
            );
          },
        ),
        GoRoute(
          path: AppRoutes.faceSuccess,
          builder: (_, _) => const FaceSuccessScreen(),
        ),
        GoRoute(
          path: AppRoutes.faceFailure,
          builder: (context, state) => FaceFailureScreen(
            message: state.uri.queryParameters['message'] ?? 'Verification failed',
          ),
        ),
        GoRoute(
          path: AppRoutes.history,
          builder: (_, _) => const HistoryScreen(),
        ),
        GoRoute(
          path: AppRoutes.notifications,
          builder: (_, _) => const NotificationsScreen(),
        ),
        GoRoute(
          path: AppRoutes.profile,
          builder: (_, _) => const ProfileScreen(),
        ),
        GoRoute(
          path: AppRoutes.admin,
          builder: (_, _) => const AdminDashboardScreen(),
        ),
      ],
      errorBuilder: (context, state) => Scaffold(
        appBar: AppBar(title: const Text('Not found')),
        body: Center(child: Text('Route ${state.uri} not found')),
      ),
    );
  }

  static AttendanceType _parseType(String? raw) =>
      raw == 'out' ? AttendanceType.clockOut : AttendanceType.clockIn;
}

extension RouterContextX on BuildContext {
  AuthProvider get auth => read<AuthProvider>();
}
