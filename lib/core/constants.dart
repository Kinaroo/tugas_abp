import 'package:flutter/material.dart';

class AppColors {
  AppColors._();
  static const deepNavy = Color(0xFF0B1D3A);
  static const safetyOrange = Color(0xFFFF6B35);
  static const white = Color(0xFFFFFFFF);
  static const lightSurface = Color(0xFFF6F7FB);
  static const darkSurface = Color(0xFF13243F);
  static const success = Color(0xFF2E7D32);
  static const danger = Color(0xFFC62828);
  static const warning = Color(0xFFF9A825);
  static const muted = Color(0xFF7A869A);
}

class AppRoutes {
  AppRoutes._();
  static const splash = '/';
  static const login = '/login';
  static const dashboard = '/dashboard';
  static const gpsValidation = '/clock/gps';
  static const selfieCapture = '/clock/selfie';
  static const faceSuccess = '/clock/success';
  static const faceFailure = '/clock/failure';
  static const history = '/history';
  static const notifications = '/notifications';
  static const profile = '/profile';
  static const admin = '/admin';
}

class AppConstants {
  AppConstants._();
  static const String defaultFactoryId = 'default-factory';
  static const double defaultGeofenceRadiusMeters = 500.0;
  static const String emailDomain = 'factory.local';
  static const String deepLinkScheme = 'abp';
  static const String deepLinkHost = 'attendance';
  static const Duration faceDetectionDebounce = Duration(milliseconds: 400);
  static const int historyPageSize = 20;
}
