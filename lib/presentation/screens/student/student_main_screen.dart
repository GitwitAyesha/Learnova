
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:learnova/core/theme/app_colors.dart';
import 'package:learnova/presentation/controllers/student_controller.dart';
import 'package:learnova/presentation/widgets/student_bottom_nav.dart';

import 'student_home_screen.dart';
import 'student_explore_screen.dart';
import 'student_ai_screen.dart';
import 'student_bookings_screen.dart';
import 'student_profile_screen.dart';
import 'student_marketplace_screen.dart';
import 'student_my_resources_screen.dart';
import 'instructor_search_screen.dart';

class StudentMainScreen extends StatefulWidget {
  const StudentMainScreen({super.key});

  @override
  State<StudentMainScreen> createState() =>
      _StudentMainScreenState();
}

class _StudentMainScreenState extends State<StudentMainScreen> {
  final StudentController studentController =
  Get.isRegistered<StudentController>()
      ? Get.find<StudentController>()
      : Get.put(StudentController());

  int selectedIndex = 0;

  void changeTab(int index) {
    if (index < 0 || index > 4) return;

    setState(() {
      selectedIndex = index;
    });
  }

  void openMarketplace() {
    setState(() {
      selectedIndex = 5;
    });
  }

  void openMyResources() {
    setState(() {
      selectedIndex = 6;
    });
  }

  void openInstructorSearch() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const InstructorSearchScreen(),
      ),
    );
  }

  Widget getSelectedScreen() {
    switch (selectedIndex) {
      case 0:
        return StudentHomeScreen(
          onExploreTap: () => changeTab(1),
          onAiTap: () => changeTab(2),
          onBookingsTap: () => changeTab(3),
          onMarketplaceTap: openMarketplace,
          onSearchTap: openInstructorSearch,
        );

      case 1:
        return StudentExploreScreen(
          onMarketplaceTap: openMarketplace,
        );

      case 2:
        return const StudentAiScreen();

      case 3:
        return const StudentBookingsScreen();

      case 4:
        return const StudentProfileScreen();

      case 5:
        return const StudentMarketplaceScreen();

      case 6:
        return const StudentMyResourcesScreen();

      default:
        return const StudentProfileScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      body: getSelectedScreen(),

      bottomNavigationBar: StudentBottomNav(
        selectedIndex:
        selectedIndex >= 5 ? 1 : selectedIndex,
        onTap: changeTab,
      ),
    );
  }
}
