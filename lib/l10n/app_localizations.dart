import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Factory Attendance'**
  String get appTitle;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginTitle;

  /// No description provided for @loginNikLabel.
  ///
  /// In en, this message translates to:
  /// **'NIK (Employee ID)'**
  String get loginNikLabel;

  /// No description provided for @loginPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginPasswordLabel;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get loginButton;

  /// No description provided for @loginErrorNik.
  ///
  /// In en, this message translates to:
  /// **'NIK must be 6-10 digits'**
  String get loginErrorNik;

  /// No description provided for @loginErrorPassword.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get loginErrorPassword;

  /// No description provided for @dashboardGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String dashboardGreeting(String name);

  /// No description provided for @dashboardStatusNotClockedIn.
  ///
  /// In en, this message translates to:
  /// **'Not clocked in'**
  String get dashboardStatusNotClockedIn;

  /// No description provided for @dashboardStatusClockedInAt.
  ///
  /// In en, this message translates to:
  /// **'Clocked in at {time}'**
  String dashboardStatusClockedInAt(String time);

  /// No description provided for @dashboardStatusClockedOutAt.
  ///
  /// In en, this message translates to:
  /// **'Clocked out at {time}'**
  String dashboardStatusClockedOutAt(String time);

  /// No description provided for @dashboardClockIn.
  ///
  /// In en, this message translates to:
  /// **'Clock In'**
  String get dashboardClockIn;

  /// No description provided for @dashboardClockOut.
  ///
  /// In en, this message translates to:
  /// **'Clock Out'**
  String get dashboardClockOut;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// No description provided for @navNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get navNotifications;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @navAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get navAdmin;

  /// No description provided for @gpsTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify Location'**
  String get gpsTitle;

  /// No description provided for @gpsInsideRadius.
  ///
  /// In en, this message translates to:
  /// **'You are inside the factory area.'**
  String get gpsInsideRadius;

  /// No description provided for @gpsOutsideRadius.
  ///
  /// In en, this message translates to:
  /// **'You are {distance} m away from the factory.'**
  String gpsOutsideRadius(String distance);

  /// No description provided for @gpsContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get gpsContinue;

  /// No description provided for @selfieTitle.
  ///
  /// In en, this message translates to:
  /// **'Take a Selfie'**
  String get selfieTitle;

  /// No description provided for @selfieHint.
  ///
  /// In en, this message translates to:
  /// **'Center your face inside the oval and keep your eyes open.'**
  String get selfieHint;

  /// No description provided for @selfieCapture.
  ///
  /// In en, this message translates to:
  /// **'Capture'**
  String get selfieCapture;

  /// No description provided for @successTitle.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get successTitle;

  /// No description provided for @successSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your attendance has been recorded.'**
  String get successSubtitle;

  /// No description provided for @successDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get successDone;

  /// No description provided for @failureTitle.
  ///
  /// In en, this message translates to:
  /// **'Verification Failed'**
  String get failureTitle;

  /// No description provided for @failureRetry.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get failureRetry;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'Attendance History'**
  String get historyTitle;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No attendance recorded yet.'**
  String get historyEmpty;

  /// No description provided for @historyFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get historyFilterAll;

  /// No description provided for @historyFilterIn.
  ///
  /// In en, this message translates to:
  /// **'Clock-In'**
  String get historyFilterIn;

  /// No description provided for @historyFilterOut.
  ///
  /// In en, this message translates to:
  /// **'Clock-Out'**
  String get historyFilterOut;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No notifications.'**
  String get notificationsEmpty;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @profileSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get profileSignOut;

  /// No description provided for @profileLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get profileLanguage;

  /// No description provided for @profileTheme.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get profileTheme;

  /// No description provided for @adminTitle.
  ///
  /// In en, this message translates to:
  /// **'Admin Dashboard'**
  String get adminTitle;

  /// No description provided for @adminCheckIns.
  ///
  /// In en, this message translates to:
  /// **'Check-Ins'**
  String get adminCheckIns;

  /// No description provided for @adminCheckOuts.
  ///
  /// In en, this message translates to:
  /// **'Check-Outs'**
  String get adminCheckOuts;

  /// No description provided for @adminOnSite.
  ///
  /// In en, this message translates to:
  /// **'On Site'**
  String get adminOnSite;

  /// No description provided for @adminWeeklyTrend.
  ///
  /// In en, this message translates to:
  /// **'Last 7 Days'**
  String get adminWeeklyTrend;

  /// No description provided for @adminEmployees.
  ///
  /// In en, this message translates to:
  /// **'Employees'**
  String get adminEmployees;

  /// No description provided for @adminSearch.
  ///
  /// In en, this message translates to:
  /// **'Search by name or NIK'**
  String get adminSearch;

  /// No description provided for @adminExport.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get adminExport;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
