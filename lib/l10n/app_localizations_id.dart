// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Absensi Pabrik';

  @override
  String get loginTitle => 'Masuk';

  @override
  String get loginNikLabel => 'NIK (ID Karyawan)';

  @override
  String get loginPasswordLabel => 'Kata Sandi';

  @override
  String get loginButton => 'Masuk';

  @override
  String get loginErrorNik => 'NIK harus 6-10 digit';

  @override
  String get loginErrorPassword => 'Kata sandi minimal 6 karakter';

  @override
  String dashboardGreeting(String name) {
    return 'Halo, $name';
  }

  @override
  String get dashboardStatusNotClockedIn => 'Belum absen masuk';

  @override
  String dashboardStatusClockedInAt(String time) {
    return 'Absen masuk pukul $time';
  }

  @override
  String dashboardStatusClockedOutAt(String time) {
    return 'Absen pulang pukul $time';
  }

  @override
  String get dashboardClockIn => 'Absen Masuk';

  @override
  String get dashboardClockOut => 'Absen Pulang';

  @override
  String get navHome => 'Beranda';

  @override
  String get navHistory => 'Riwayat';

  @override
  String get navNotifications => 'Notifikasi';

  @override
  String get navProfile => 'Profil';

  @override
  String get navAdmin => 'Admin';

  @override
  String get gpsTitle => 'Verifikasi Lokasi';

  @override
  String get gpsInsideRadius => 'Anda berada di area pabrik.';

  @override
  String gpsOutsideRadius(String distance) {
    return 'Anda $distance m dari pabrik.';
  }

  @override
  String get gpsContinue => 'Lanjutkan';

  @override
  String get selfieTitle => 'Ambil Swafoto';

  @override
  String get selfieHint =>
      'Posisikan wajah di dalam bingkai oval dan buka mata.';

  @override
  String get selfieCapture => 'Ambil';

  @override
  String get successTitle => 'Terverifikasi';

  @override
  String get successSubtitle => 'Absensi Anda telah tercatat.';

  @override
  String get successDone => 'Selesai';

  @override
  String get failureTitle => 'Verifikasi Gagal';

  @override
  String get failureRetry => 'Coba Lagi';

  @override
  String get historyTitle => 'Riwayat Absensi';

  @override
  String get historyEmpty => 'Belum ada riwayat absensi.';

  @override
  String get historyFilterAll => 'Semua';

  @override
  String get historyFilterIn => 'Masuk';

  @override
  String get historyFilterOut => 'Pulang';

  @override
  String get notificationsTitle => 'Notifikasi';

  @override
  String get notificationsEmpty => 'Tidak ada notifikasi.';

  @override
  String get profileTitle => 'Profil';

  @override
  String get profileSignOut => 'Keluar';

  @override
  String get profileLanguage => 'Bahasa';

  @override
  String get profileTheme => 'Mode Gelap';

  @override
  String get adminTitle => 'Dasbor Admin';

  @override
  String get adminCheckIns => 'Absen Masuk';

  @override
  String get adminCheckOuts => 'Absen Pulang';

  @override
  String get adminOnSite => 'Di Lokasi';

  @override
  String get adminWeeklyTrend => '7 Hari Terakhir';

  @override
  String get adminEmployees => 'Karyawan';

  @override
  String get adminSearch => 'Cari berdasarkan nama atau NIK';

  @override
  String get adminExport => 'Ekspor CSV';
}
