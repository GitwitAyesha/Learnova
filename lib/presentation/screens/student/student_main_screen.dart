
import 'package:flutter/material.dart';

import 'package:learnova/core/theme/app_colors.dart';
import 'package:learnova/presentation/screens/student/student_home_screen.dart';
import 'package:learnova/presentation/screens/student/student_explore_screen.dart';
import 'package:learnova/presentation/screens/student/booking_screen.dart';
import 'package:learnova/presentation/widgets/student_bottom_nav.dart';

class StudentMainScreen extends StatefulWidget {
  const StudentMainScreen({super.key});

  @override
  State<StudentMainScreen> createState() =>
      _StudentMainScreenState();
}

class _StudentMainScreenState extends State<StudentMainScreen> {
  int selectedIndex = 0;

  // BOTTOM NAVIGATION SCREENS
  Widget getSelectedScreen() {
    switch (selectedIndex) {
    // HOME
      case 0:
        return const StudentHomeScreen();

    // EXPLORE
      case 1:
        return const StudentExploreScreen();

    // AI ASSISTANT
      case 2:
        return const StudentPlaceholderScreen(
          title: 'AI Assistant',
          icon: Icons.auto_awesome,
        );

    // BOOKINGS - ACTUAL BOOKING SCREEN
      case 3:
        return const BookingScreen(
          instructorName: 'Ahmed Raza',
          subject: 'Flutter Development',
          hourlyRate: 2500,
        );

    // PROFILE
      case 4:
        return const StudentPlaceholderScreen(
          title: 'Student Profile',
          icon: Icons.person_outline,
        );

      default:
        return const StudentHomeScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      // SELECTED SCREEN
      body: getSelectedScreen(),

      // EXISTING BOTTOM NAVIGATION - NO DESIGN CHANGE
      bottomNavigationBar: StudentBottomNav(
        selectedIndex: selectedIndex,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });

          print('Bottom Nav Clicked: $index');
        },
      ),
    );
  }
}

// PLACEHOLDER SCREENS FOR AI AND PROFILE
class StudentPlaceholderScreen extends StatelessWidget {
  final String title;
  final IconData icon;

  const StudentPlaceholderScreen({
    super.key,
    required this.title,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: AppColors.primary,
                size: 65,
              ),

              const SizedBox(height: 15),

              Text(
                title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.dark,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Coming Soon',
                style: TextStyle(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
