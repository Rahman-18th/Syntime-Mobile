import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syntime_app/core/l10n/app_localizations.dart';
import 'package:syntime_app/core/network/api_client.dart';
import 'package:syntime_app/features/attendance/data/models/attendance_record_model.dart';
import 'package:syntime_app/features/auth/presentation/pages/login_page.dart';
import 'package:syntime_app/features/payslip/data/models/payslip_model.dart';
import 'package:syntime_app/features/schedule/data/models/schedule_model.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Data models & localization', () {
    test('ScheduleModel parses today shift and upcoming items', () {
      final schedule = ScheduleModel.fromJson({
        'workDate': '2026-12-04',
        'workLocation': 'HQ Jakarta',
        'department': 'Engineering',
        'company': 'SynTime Tech',
        'today': {
          'shiftName': 'Morning Shift',
          'startTime': '08:00',
          'endTime': '17:00',
          'duration': '8h 00m',
        },
        'upcoming': [
          {'dayTitle': 'Saturday', 'status': 'off'},
          {
            'dayTitle': 'Monday',
            'status': 'scheduled',
            'shiftName': 'Morning Shift',
            'startTime': '08:00',
            'endTime': '17:00',
          },
        ],
      });

      expect(schedule.hasTodaySchedule, isTrue);
      expect(schedule.shiftName, 'Morning Shift');
      expect(schedule.upcomingSchedules, hasLength(2));
      expect(schedule.upcomingSchedules[0].subtitle, 'Off Day');
      expect(
        schedule.upcomingSchedules[1].subtitle,
        'Morning Shift • 08:00 - 17:00',
      );
    });

    test('AttendanceRecordModel formats permission status and hours', () {
      final record = AttendanceRecordModel.fromJson({
        'date': '2026-12-04T00:00:00.000Z',
        'checkInAt': '2026-12-04T01:00:00.000Z',
        'checkOutAt': '2026-12-04T09:30:00.000Z',
        'location': 'HQ Office',
        'status': 'permission',
      });

      expect(record.status, 'Permission');
      expect(record.note, 'Approved permission.');
      expect(record.totalHours, '8h 30m');
    });

    test('PayslipModel formats month, status, and income breakdown', () {
      final payslip = PayslipModel.fromJson({
        'id': '12',
        'periodMonth': 12,
        'periodYear': 2026,
        'basicSalary': 6000000,
        'totalIncome': 7000000,
        'totalDeduction': 250000,
        'takeHomePay': 6750000,
        'status': 'published',
      });

      expect(payslip.month, 'December 2026');
      expect(payslip.status, 'Published');
      expect(payslip.components, hasLength(3));
      expect(payslip.components[1].amount, 1000000);
    });

    test('AppLanguageController persists selected language code', () async {
      await AppLanguageController.setLanguage(AppLanguageController.indonesian);
      expect(AppLanguageController.currentCode.value, 'id');
      expect(AppLanguageController.displayName, 'Bahasa Indonesia');

      AppLanguageController.currentCode.value = AppLanguageController.english;
      await AppLanguageController.load();
      expect(AppLanguageController.currentCode.value, 'id');
    });

    test('ApiClient resolves multipart MIME types from magic bytes', () async {
      final tmpDir = await Directory.systemTemp.createTemp('syntime_upload_');
      try {
        final jpegFile = File('${tmpDir.path}/SELFIE_CAPTURE.TMP')
          ..writeAsBytesSync([0xff, 0xd8, 0xff, 0xe0, 0x00]);
        final jpegSpec =
            await ApiClient.resolveMultipartFileSpec(jpegFile, jpegFile.path);
        expect(jpegSpec.filename, 'SELFIE_CAPTURE.jpg');
        expect(jpegSpec.contentType?.mimeType, 'image/jpeg');

        final pngFile = File('${tmpDir.path}/badge.png')
          ..writeAsBytesSync(
              [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]);
        final pngSpec =
            await ApiClient.resolveMultipartFileSpec(pngFile, pngFile.path);
        expect(pngSpec.filename, 'badge.png');
        expect(pngSpec.contentType?.mimeType, 'image/png');
      } finally {
        await tmpDir.delete(recursive: true);
      }
    });
  });

  testWidgets('LoginPage renders real login form and updates on language change',
      (WidgetTester tester) async {
    await AppLanguageController.setLanguage(AppLanguageController.english);

    await tester.pumpWidget(
      AppLanguageScope(
        notifier: AppLanguageController.currentCode,
        child: const MaterialApp(
          home: LoginPage(),
        ),
      ),
    );

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('Continue with Google'), findsNothing);

    await AppLanguageController.setLanguage(AppLanguageController.indonesian);
    await tester.pump();

    expect(find.text('Selamat datang'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
  });
}
