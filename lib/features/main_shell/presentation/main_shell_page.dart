import 'package:flutter/material.dart';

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

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();

    _pages = [
      HomePage(
        onOpenTab: _openTab,
      ),
      const AttendancePage(),
      const ClockPage(),
      const RequestPage(),
      const ProfilePage(),
    ];
  }

  void _openTab(int index) {
    if (index == selectedIndex) {
      return;
    }

    setState(() {
      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: selectedIndex,
          children: _pages,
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
