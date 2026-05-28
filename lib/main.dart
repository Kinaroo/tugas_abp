import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'app/router.dart';
import 'app/theme.dart';
import 'data/local/local_cache.dart';
import 'data/services/admin_service.dart';
import 'data/services/attendance_service.dart';
import 'data/services/auth_service.dart';
import 'data/services/face_service.dart';
import 'data/services/location_service.dart';
import 'data/services/notification_service.dart';
import 'data/services/storage_service.dart';
import 'firebase_options.dart';
import 'l10n/app_localizations.dart';
import 'providers/admin_provider.dart';
import 'providers/attendance_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/locale_provider.dart';
import 'providers/location_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/theme_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );
  await LocalCache.init();
  final cache = LocalCache();

  final authService = AuthService();
  final notificationService = NotificationService();
  final attendanceService = AttendanceService();
  final locationService = LocationService();
  final faceService = FaceService();
  final storageService = StorageService();
  final adminService = AdminService();

  runApp(AbpApp(
    cache: cache,
    authService: authService,
    notificationService: notificationService,
    attendanceService: attendanceService,
    locationService: locationService,
    faceService: faceService,
    storageService: storageService,
    adminService: adminService,
  ));
}

class AbpApp extends StatefulWidget {
  const AbpApp({
    required this.cache,
    required this.authService,
    required this.notificationService,
    required this.attendanceService,
    required this.locationService,
    required this.faceService,
    required this.storageService,
    required this.adminService,
    super.key,
  });

  final LocalCache cache;
  final AuthService authService;
  final NotificationService notificationService;
  final AttendanceService attendanceService;
  final LocationService locationService;
  final FaceService faceService;
  final StorageService storageService;
  final AdminService adminService;

  @override
  State<AbpApp> createState() => _AbpAppState();
}

class _AbpAppState extends State<AbpApp> {
  late final AuthProvider _auth;

  @override
  void initState() {
    super.initState();
    _auth = AuthProvider(
      authService: widget.authService,
      notificationService: widget.notificationService,
      cache: widget.cache,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: _auth),
        ChangeNotifierProvider(
          create: (_) => AttendanceProvider(
            attendanceService: widget.attendanceService,
            storageService: widget.storageService,
            faceService: widget.faceService,
            cache: widget.cache,
          ),
        ),
        ChangeNotifierProvider(create: (_) => LocationProvider(widget.locationService)),
        ChangeNotifierProvider(create: (_) => NotificationProvider(widget.notificationService)),
        ChangeNotifierProvider(create: (_) => AdminProvider(widget.adminService)),
        ChangeNotifierProvider(create: (_) => ThemeProvider(widget.cache)),
        ChangeNotifierProvider(create: (_) => LocaleProvider(widget.cache)),
      ],
      child: Consumer2<ThemeProvider, LocaleProvider>(
        builder: (context, theme, locale, _) {
          final router = AppRouter.create(_auth);
          return MaterialApp.router(
            title: 'Factory Attendance',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: theme.mode,
            locale: locale.locale,
            supportedLocales: const [Locale('en'), Locale('id')],
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
            ],
            routerConfig: router,
          );
        },
      ),
    );
  }
}
