// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Factory Attendance';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginNikLabel => 'NIK (Employee ID)';

  @override
  String get loginPasswordLabel => 'Password';

  @override
  String get loginButton => 'Sign In';

  @override
  String get loginErrorNik => 'NIK must be 6-10 digits';

  @override
  String get loginErrorPassword => 'Password must be at least 6 characters';

  @override
  String dashboardGreeting(String name) {
    return 'Hello, $name';
  }

  @override
  String get dashboardStatusNotClockedIn => 'Not clocked in';

  @override
  String dashboardStatusClockedInAt(String time) {
    return 'Clocked in at $time';
  }

  @override
  String dashboardStatusClockedOutAt(String time) {
    return 'Clocked out at $time';
  }

  @override
  String get dashboardClockIn => 'Clock In';

  @override
  String get dashboardClockOut => 'Clock Out';

  @override
  String get navHome => 'Home';

  @override
  String get navHistory => 'History';

  @override
  String get navNotifications => 'Notifications';

  @override
  String get navProfile => 'Profile';

  @override
  String get navAdmin => 'Admin';

  @override
  String get gpsTitle => 'Verify Location';

  @override
  String get gpsInsideRadius => 'You are inside the factory area.';

  @override
  String gpsOutsideRadius(String distance) {
    return 'You are $distance m away from the factory.';
  }

  @override
  String get gpsContinue => 'Continue';

  @override
  String get selfieTitle => 'Take a Selfie';

  @override
  String get selfieHint =>
      'Center your face inside the oval and keep your eyes open.';

  @override
  String get selfieCapture => 'Capture';

  @override
  String get successTitle => 'Verified';

  @override
  String get successSubtitle => 'Your attendance has been recorded.';

  @override
  String get successDone => 'Done';

  @override
  String get failureTitle => 'Verification Failed';

  @override
  String get failureRetry => 'Try Again';

  @override
  String get historyTitle => 'Attendance History';

  @override
  String get historyEmpty => 'No attendance recorded yet.';

  @override
  String get historyFilterAll => 'All';

  @override
  String get historyFilterIn => 'Clock-In';

  @override
  String get historyFilterOut => 'Clock-Out';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsEmpty => 'No notifications.';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileSignOut => 'Sign Out';

  @override
  String get profileLanguage => 'Language';

  @override
  String get profileTheme => 'Dark Mode';

  @override
  String get adminTitle => 'Admin Dashboard';

  @override
  String get adminCheckIns => 'Check-Ins';

  @override
  String get adminCheckOuts => 'Check-Outs';

  @override
  String get adminOnSite => 'On Site';

  @override
  String get adminWeeklyTrend => 'Last 7 Days';

  @override
  String get adminEmployees => 'Employees';

  @override
  String get adminSearch => 'Search by name or NIK';

  @override
  String get adminExport => 'Export CSV';
}
