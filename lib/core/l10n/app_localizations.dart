import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppLanguageController {
  AppLanguageController._();

  static const String _storageKey = 'app_language_code';
  static const String english = 'en';
  static const String indonesian = 'id';

  static final ValueNotifier<String> currentCode = ValueNotifier<String>(english);

  static Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_storageKey);
      if (saved == english || saved == indonesian) {
        currentCode.value = saved!;
      }
    } catch (_) {}
  }

  static Future<void> setLanguage(String code) async {
    final normalized = code == indonesian ? indonesian : english;
    currentCode.value = normalized;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, normalized);
    } catch (_) {}
  }

  static String get displayName =>
      currentCode.value == indonesian ? 'Bahasa Indonesia' : 'English';
}

class AppLanguageScope extends InheritedNotifier<ValueNotifier<String>> {
  const AppLanguageScope({
    super.key,
    required ValueNotifier<String> notifier,
    required super.child,
  }) : super(notifier: notifier);

  static String codeOf(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppLanguageScope>();
    return scope?.notifier?.value ?? AppLanguageController.currentCode.value;
  }
}

class AppL10n {
  AppL10n._();

  static String t(BuildContext context, String key) {
    final code = AppLanguageScope.codeOf(context);
    final dict = code == AppLanguageController.indonesian ? _id : _en;
    return dict[key] ?? _en[key] ?? key;
  }

  static const Map<String, String> _en = {
    'nav_home': 'Home',
    'nav_attendance': 'Attendance',
    'nav_request': 'Request',
    'nav_profile': 'Profile',
    'welcome_back': 'Welcome back',
    'welcome_sub':
        'Sign in to manage your attendance, leave, and work schedule with SynTime.',
    'sign_in': 'Sign In',
    'signing_in': 'Signing In...',
    'forgot_q': 'Forgot?',
    'email_address': 'Email Address',
    'enter_email': 'Enter your email',
    'password': 'Password',
    'enter_password': 'Enter your password',
    'profile_title': 'Profile',
    'settings': 'Settings',
    'personal_info': 'Personal Information',
    'personal_info_sub': 'View and manage your personal data',
    'payslip': 'Payslip',
    'payslip_sub': 'View your salary and payslip history',
    'notifications': 'Notifications',
    'notifications_sub': 'View your latest notifications',
    'notification_settings': 'Notification Settings',
    'notification_settings_sub': 'Manage attendance reminder',
    'security': 'Security',
    'security_sub': 'Password and account security',
    'language': 'Language',
    'logout': 'Logout',
    'logout_confirm': 'Are you sure you want to logout?',
    'cancel': 'Cancel',
    'save': 'Save',
    'retry': 'Retry',
    'choose_language': 'Choose Language',
    'save_language': 'Save Language',
    'language_saved': 'Language updated.',
    'attendance_reminder': 'Attendance Reminder',
    'clock_in_reminder': 'Clock In Reminder',
    'clock_in_reminder_sub': 'Remind me before working hours',
    'clock_out_reminder': 'Clock Out Reminder',
    'clock_out_reminder_sub': 'Remind me after working hours',
    'app_notification': 'Application Notification',
    'request_approval': 'Request Approval',
    'request_approval_sub': 'Notify when request status changes',
    'payslip_notif': 'Payslip Notification',
    'payslip_notif_sub': 'Notify when payslip is available',
    'save_notif_settings': 'Save Notification Settings',
    'notif_settings_saved': 'Notification settings saved.',
    'security_settings': 'Security Settings',
    'account_protected': 'Account Protected',
    'account_protected_sub': 'Keep your password and account access secure.',
    'change_password': 'Change Password',
    'change_password_sub': 'Update your login password',
    'today_shift': 'Today Shift',
    'today_shift_sub': 'Your work schedule detail',
    'work_location': 'Work Location',
    'next_schedule': 'Next Schedule',
  };

  static const Map<String, String> _id = {
    'nav_home': 'Beranda',
    'nav_attendance': 'Absensi',
    'nav_request': 'Pengajuan',
    'nav_profile': 'Profil',
    'welcome_back': 'Selamat datang',
    'welcome_sub':
        'Masuk untuk mengelola absensi, pengajuan izin, dan jadwal kerja Anda bersama SynTime.',
    'sign_in': 'Masuk',
    'signing_in': 'Sedang masuk...',
    'forgot_q': 'Lupa?',
    'email_address': 'Alamat Email',
    'enter_email': 'Masukkan email Anda',
    'password': 'Kata Sandi',
    'enter_password': 'Masukkan kata sandi Anda',
    'profile_title': 'Profil',
    'settings': 'Pengaturan',
    'personal_info': 'Informasi Pribadi',
    'personal_info_sub': 'Lihat dan kelola data pribadi Anda',
    'payslip': 'Slip Gaji',
    'payslip_sub': 'Lihat gaji dan riwayat slip gaji Anda',
    'notifications': 'Notifikasi',
    'notifications_sub': 'Lihat notifikasi terbaru Anda',
    'notification_settings': 'Pengaturan Notifikasi',
    'notification_settings_sub': 'Kelola pengingat absensi',
    'security': 'Keamanan',
    'security_sub': 'Kata sandi dan keamanan akun',
    'language': 'Bahasa',
    'logout': 'Keluar',
    'logout_confirm': 'Apakah Anda yakin ingin keluar?',
    'cancel': 'Batal',
    'save': 'Simpan',
    'retry': 'Coba Lagi',
    'choose_language': 'Pilih Bahasa',
    'save_language': 'Simpan Bahasa',
    'language_saved': 'Bahasa berhasil diperbarui.',
    'attendance_reminder': 'Pengingat Absensi',
    'clock_in_reminder': 'Pengingat Clock In',
    'clock_in_reminder_sub': 'Ingatkan sebelum jam kerja dimulai',
    'clock_out_reminder': 'Pengingat Clock Out',
    'clock_out_reminder_sub': 'Ingatkan setelah jam kerja selesai',
    'app_notification': 'Notifikasi Aplikasi',
    'request_approval': 'Persetujuan Pengajuan',
    'request_approval_sub': 'Beri tahu saat status pengajuan berubah',
    'payslip_notif': 'Notifikasi Slip Gaji',
    'payslip_notif_sub': 'Beri tahu saat slip gaji tersedia',
    'save_notif_settings': 'Simpan Pengaturan Notifikasi',
    'notif_settings_saved': 'Pengaturan notifikasi tersimpan.',
    'security_settings': 'Pengaturan Keamanan',
    'account_protected': 'Akun Terlindungi',
    'account_protected_sub': 'Jaga kata sandi dan akses akun Anda tetap aman.',
    'change_password': 'Ubah Kata Sandi',
    'change_password_sub': 'Perbarui kata sandi login Anda',
    'today_shift': 'Shift Hari Ini',
    'today_shift_sub': 'Detail jadwal kerja Anda',
    'work_location': 'Lokasi Kerja',
    'next_schedule': 'Jadwal Berikutnya',
  };
}
