import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syntime_app/core/config/api_config.dart';
import 'package:syntime_app/core/l10n/app_localizations.dart';
import 'package:syntime_app/core/network/api_client.dart';
import 'package:syntime_app/core/theme/app_design_system.dart';
import 'package:syntime_app/features/attendance/data/models/attendance_record_model.dart';
import 'package:syntime_app/features/auth/presentation/pages/login_page.dart';
import 'package:syntime_app/features/clock/presentation/widgets/clock_page_widgets.dart';
import 'package:syntime_app/features/home/data/models/attendance_summary_model.dart';
import 'package:syntime_app/features/home/presentation/widgets/home_page_widgets.dart';
import 'package:syntime_app/features/payslip/data/models/payslip_model.dart';
import 'package:syntime_app/features/profile/data/models/profile_model.dart';
import 'package:syntime_app/features/request/presentation/widgets/request_page_widgets.dart';
import 'package:syntime_app/features/schedule/data/models/schedule_model.dart';
import 'package:syntime_app/shared/widgets/app_bottom_nav.dart';
import 'package:syntime_app/shared/widgets/app_design_widgets.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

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

    test('formatClockDistance renders concise m and km units', () {
      expect(formatClockDistance(34.2), '34 m');
      expect(formatClockDistance(1480), '1.5 km');
      expect(formatClockDistance(157260), '157 km');
    });
  });

  group('UI redesign & regression widgets', () {
    testWidgets(
        'LoginPage renders real login form, updates on language change, and shows inline error cleanly',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 760);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await AppLanguageController.setLanguage(AppLanguageController.english);

      await tester.pumpWidget(
        AppLanguageScope(
          notifier: AppLanguageController.currentCode,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(1.25)),
              child: LoginPage(),
            ),
          ),
        ),
      );

      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.text('Sign In'), findsOneWidget);
      expect(find.text('Continue with Google'), findsNothing);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Sign In'));
      await tester.pump();
      expect(find.text('Email and password are required.'), findsOneWidget);

      await AppLanguageController.setLanguage(AppLanguageController.indonesian);
      await tester.pump();

      expect(find.text('Selamat datang'), findsOneWidget);
      expect(find.text('Masuk'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'HomeCurvedHeroSection strips double comma and HomeQuickActions removes duplicate Clock tile',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      const summary = AttendanceSummaryModel(
        greeting: 'Good Morning,',
        employeeName: 'Rahman',
        employeeRole: 'Engineer',
        workLocation: 'HQ Jakarta',
        todayLabel: 'Saturday, 5 December 2026',
        attendanceStatus: 'Not Checked In',
        checkInTime: '--:--',
        checkOutTime: '--:--',
        totalHours: '--',
        shiftName: 'Morning Shift',
        shiftTime: '08:00 - 17:00',
        shiftLocation: 'HQ Jakarta',
        remainingLeave: 12,
        presentCount: 18,
        lateCount: 1,
        leaveCount: 2,
        absentCount: 0,
        notificationCount: 1,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    HomeCurvedHeroSection(
                      summary: summary,
                      onNotificationTap: () {},
                      onShiftTap: () {},
                      onClockTap: () {},
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: HomeQuickActions(
                        onScheduleTap: () {},
                        onPayslipTap: () {},
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Good Morning, Rahman'), findsOneWidget);
      expect(find.textContaining(',,'), findsNothing);
      expect(find.text('Schedule'), findsOneWidget);
      expect(find.text('Payslip'), findsOneWidget);
      expect(find.text('Clock'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('RequestSummaryCard displays 0 instead of dash when leave is null',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(
            body: RequestSummaryCard(
              pendingRequests: 2,
              approvedThisMonth: 4,
              availableLeave: null,
            ),
          ),
        ),
      );

      expect(find.text('0'), findsOneWidget);
      expect(find.text('-'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('AppBottomNav uses consistent fingerprint icon across tabs at 360px',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      for (final activeIndex in [0, 1, 2, 3, 4]) {
        await tester.pumpWidget(
          AppLanguageScope(
            notifier: AppLanguageController.currentCode,
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: Scaffold(
                bottomNavigationBar: AppBottomNav(
                  selectedIndex: activeIndex,
                  onItemSelected: (_) {},
                ),
              ),
            ),
          ),
        );

        final fingerprintFinder = find.byWidgetPredicate(
          (widget) =>
              widget is PhosphorIcon &&
              widget.icon == PhosphorIconsDuotone.fingerprint,
        );
        expect(fingerprintFinder, findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });

    test('ProfileModel, AttendanceSummaryModel, and ApiConfig parse avatarUrl', () {
      final profileWithAvatar = ProfileModel.fromJson({
        'name': 'Rahman',
        'employeeId': 'EMP-01',
        'company': 'SynTime Tech',
        'department': 'IT',
        'position': 'Software Engineer',
        'workType': 'full_time',
        'email': 'rahman@syntime.id',
        'phone': '08123456789',
        'location': 'Semarang',
        'avatarUrl': '/profile/me/avatar?v=12345',
      });
      expect(profileWithAvatar.avatarUrl, '/profile/me/avatar?v=12345');

      final profileWithoutAvatar = ProfileModel.fromJson({
        'name': 'Rahman',
        'avatarUrl': '   ',
      });
      expect(profileWithoutAvatar.avatarUrl, isNull);

      final summary = AttendanceSummaryModel.fromJson({
        'employee': {
          'name': 'Rahman',
          'role': 'Engineer',
          'workLocation': 'Semarang',
          'avatarUrl': '/profile/me/avatar?v=99',
        },
        'today': {'date': '2026-12-05', 'attendanceStatus': 'present'},
      });
      expect(summary.avatarUrl, '/profile/me/avatar?v=99');

      expect(
        ApiConfig.resolveApiUrl('/profile/me/avatar?v=99'),
        '${ApiConfig.baseUrl}/profile/me/avatar?v=99',
      );
      expect(
        ApiConfig.resolveApiUrl('https://cdn.example.com/a.png'),
        'https://cdn.example.com/a.png',
      );
    });

    testWidgets('AppUserAvatar renders clean fallback initial and camera edit badge',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Center(
              child: AppUserAvatar(
                avatarUrl: null,
                name: 'Rahman',
                size: 88,
                showEditBadge: true,
                onTap: () {},
              ),
            ),
          ),
        ),
      );

      expect(find.text('R'), findsOneWidget);
      final cameraBadge = find.byWidgetPredicate(
        (widget) =>
            widget is PhosphorIcon &&
            widget.icon == PhosphorIconsDuotone.camera,
      );
      expect(cameraBadge, findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
