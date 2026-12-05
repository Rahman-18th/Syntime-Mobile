import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../shared/widgets/app_bottom_nav.dart';
import '../../attendance/presentation/pages/attendance_page.dart';
import '../../clock/presentation/pages/clock_page.dart';
import '../../home/presentation/pages/home_page.dart';
import '../../profile/presentation/pages/profile_page.dart';
import '../../request/presentation/pages/request_page.dart';

class MainShellPage extends StatefulWidget {
  const MainShellPage({
    super.key,
  });

  @override
  State<MainShellPage> createState() =>
      _MainShellPageState();
}

class _MainShellPageState
    extends State<MainShellPage> {
  int selectedIndex = 0;

  final ValueNotifier<int> _homeRefreshTrigger = ValueNotifier<int>(0);
  final ValueNotifier<int> _attendanceRefreshTrigger = ValueNotifier<int>(0);

  @override
  void dispose() {
    _homeRefreshTrigger.dispose();
    _attendanceRefreshTrigger.dispose();
    super.dispose();
  }

  void _openTab(int index) {
    if (index == selectedIndex) {
      return;
    }

    setState(() {
      selectedIndex = index;
    });
  }

  void _notifyAttendanceChanged() {
    _homeRefreshTrigger.value++;
    _attendanceRefreshTrigger.value++;
  }

  void _notifyRequestChanged() {
    _homeRefreshTrigger.value++;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: selectedIndex,
          children: [
            HomePage(
              onOpenTab: _openTab,
              refreshTrigger: _homeRefreshTrigger,
            ),
            AttendancePage(
              isActive: selectedIndex == 1,
              refreshTrigger: _attendanceRefreshTrigger,
            ),
            ClockPage(
              isActive: selectedIndex == 2,
              onAttendanceChanged: _notifyAttendanceChanged,
            ),
            RequestPage(
              isActive: selectedIndex == 3,
              onRequestChanged: _notifyRequestChanged,
            ),
            ProfilePage(
              isActive: selectedIndex == 4,
            ),
          ],
        ),
      ),

      bottomNavigationBar:
          AppBottomNav(
        selectedIndex:
            selectedIndex,

        onItemSelected:
            _openTab,
      ),
    );
  }
}
