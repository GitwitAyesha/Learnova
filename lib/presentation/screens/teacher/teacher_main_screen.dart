
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:learnova/core/theme/app_colors.dart';
import 'package:learnova/presentation/controllers/teacher_controller.dart';
import 'package:learnova/presentation/widgets/teacher_bottom_nav.dart';

import 'teacher_dashboard_screen.dart';
import 'teacher_requests_screen.dart';
import 'teacher_schedule_screen.dart';
import 'teacher_students_screen.dart';
import 'teacher_profile_screen.dart';
import 'teacher_insights_screen.dart';

class TeacherMainScreen extends StatefulWidget {
  const TeacherMainScreen({super.key});

  @override
  State<TeacherMainScreen> createState() =>
      _TeacherMainScreenState();
}

class _TeacherMainScreenState
    extends State<TeacherMainScreen> {

  // TEACHER CONTROLLER
  final TeacherController teacherController =
  Get.isRegistered<TeacherController>()
      ? Get.find<TeacherController>()
      : Get.put(TeacherController());

  // CURRENT SELECTED SCREEN
  int selectedIndex = 0;

  // INSIGHTS SELECTED TAB
  // 0 = Earnings
  // 1 = Reviews
  // 2 = Performance
  int insightsInitialTab = 0;

  // BOTTOM NAVIGATION
  void changeTab(int index) {
    if (index < 0 || index > 4) return;

    setState(() {
      selectedIndex = index;
    });

    debugPrint('TEACHER TAB: $index');
  }

  // OPEN INSIGHTS SCREEN
  void openInsights([int tab = 0]) {
    setState(() {
      insightsInitialTab = tab;
      selectedIndex = 5;
    });

    debugPrint('OPEN INSIGHTS TAB: $tab');
  }

  // SELECT SCREEN BASED ON INDEX
  Widget getSelectedScreen() {
    switch (selectedIndex) {

    // 0. DASHBOARD
      case 0:
        return TeacherDashboardScreen(
          onRequestsTap: () => changeTab(1),
          onScheduleTap: () => changeTab(2),
          onProfileTap: () => changeTab(4),

          // Open Insights: Earnings tab
          onInsightsTap: () => openInsights(0),

          // Open Insights: Reviews tab
          onReviewsTap: () => openInsights(1),
        );

    // 1. BOOKING REQUESTS
      case 1:
        return const TeacherRequestsScreen();

    // 2. TEACHER SCHEDULE
      case 2:
        return const TeacherScheduleScreen();

    // 3. TEACHER STUDENTS
      case 3:
        return const TeacherStudentsScreen();

    // 4. TEACHER PROFILE
      case 4:
        return const TeacherProfileScreen();

    // 5. TEACHER INSIGHTS
      case 5:
        return TeacherInsightsScreen(
          initialTab: insightsInitialTab,

          // BACK TO DASHBOARD
          onBack: () => changeTab(0),
        );

    // DEFAULT: DASHBOARD
      default:
        return TeacherDashboardScreen(
          onRequestsTap: () => changeTab(1),
          onScheduleTap: () => changeTab(2),
          onProfileTap: () => changeTab(4),
          onInsightsTap: () => openInsights(0),
          onReviewsTap: () => openInsights(1),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.teacherBackground,

      // CURRENT SCREEN
      body: getSelectedScreen(),

      // ONLY ONE BOTTOM NAVBAR
      bottomNavigationBar: TeacherBottomNav(
        selectedIndex:
        selectedIndex == 5 ? 0 : selectedIndex,
        onTap: changeTab,
      ),
    );
  }
}
