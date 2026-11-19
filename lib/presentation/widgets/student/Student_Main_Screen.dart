import 'package:flutter/material.dart';

import 'package:learnova/core/theme/app_colors.dart';
import 'package:learnova/presentation/screens/student/home/student_home_screen.dart';
import 'package:learnova/presentation/widgets/student/student_bottom_nav.dart';

class StudentMainScreen extends StatefulWidget {
  const StudentMainScreen({super.key});

  @override
  State<StudentMainScreen> createState() =>
      _StudentMainScreenState();
}

class _StudentMainScreenState extends State<StudentMainScreen> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      body: selectedIndex == 0
          ? const StudentHomeScreen()
          : SafeArea(
        child: Center(
          child: Text(
            [
              'Home',
              'Explore Screen',
              'AI Assistant Screen',
              'My Bookings Screen',
              'Student Profile Screen',
            ][selectedIndex],
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.dark,
            ),
          ),
        ),
      ),

      bottomNavigationBar: StudentBottomNav(
        selectedIndex: selectedIndex,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
      ),
    );
  }
}