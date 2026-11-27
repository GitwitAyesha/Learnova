
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:learnova/core/theme/app_colors.dart';
import 'package:learnova/presentation/controllers/auth_controller.dart';
import 'package:learnova/presentation/widgets/student_ui.dart';
import 'package:learnova/presentation/controllers/student_controller.dart';

import 'package:learnova/presentation/screens/auth/login_screen.dart';
import 'package:learnova/presentation/screens/shared/edit_profile_screen.dart';

import 'student_my_resources_screen.dart';

class StudentProfileScreen extends StatefulWidget {
  const StudentProfileScreen({super.key});

  @override
  State<StudentProfileScreen> createState() =>
      _StudentProfileScreenState();
}

class _StudentProfileScreenState
    extends State<StudentProfileScreen> {
  final AuthController authController =
  Get.find<AuthController>();

  bool isLoggingOut = false;

  // REAL USER DETAILS
  String get userName {
    final name = authController.userProfile['full_name']
        ?.toString()
        .trim() ??
        '';

    return name.isEmpty ? 'Student' : name;
  }

  String get userEmail {
    return authController.userProfile['email']
        ?.toString() ??
        '';
  }

  String get userPhone {
    final phone = authController.userProfile['phone']
        ?.toString()
        .trim() ??
        '';

    return phone.isEmpty ? 'Not provided' : phone;
  }

  String get userBio {
    final bio = authController.userProfile['bio']
        ?.toString()
        .trim() ??
        '';

    return bio.isEmpty ? 'Not provided' : bio;
  }

  String get initials {
    final words = userName
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList();

    if (words.isEmpty) return 'S';

    if (words.length == 1) {
      return words.first[0].toUpperCase();
    }

    return '${words.first[0]}${words.last[0]}'
        .toUpperCase();
  }

  // EDIT PROFILE NAVIGATION
  Future<void> openEditProfile() async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const EditProfileScreen(),
      ),
    );

    if (!mounted) return;

    if (updated == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully'),
        ),
      );
    }
  }

  // MY RESOURCES NAVIGATION
  void openMyResources() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const StudentMyResourcesScreen(),
      ),
    );
  }

  // LOGOUT
  Future<void> logout() async {
    if (isLoggingOut) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text(
          'Are you sure you want to log out of Learnova?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text('Log out'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    setState(() {
      isLoggingOut = true;
    });

    try {
      await authController.logout();

      if (!mounted) return;

      // Clear student-specific cached data.
      if (Get.isRegistered<StudentController>()) {
        Get.delete<StudentController>();
      }

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const LoginScreen(
            role: 'Student',
          ),
        ),
            (route) => false,
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Logout failed: $error'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoggingOut = false;
        });
      }
    }
  }

  // PROFILE HEADER
  Widget buildProfileHeader() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: StudentUi.card(),
      child: Row(
        children: [
          StudentUi.avatar(
            initials,
            radius: 32,
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  userName,
                  style: const TextStyle(
                    color: AppColors.dark,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  userEmail,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),

                const SizedBox(height: 9),

                StudentUi.pill(
                  'Student',
                  color: AppColors.studentLavenderLight,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // PERSONAL INFORMATION CARD
  Widget buildPersonalInformation() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: StudentUi.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StudentUi.title('Personal information'),

          const SizedBox(height: 16),

          StudentUi.detail(
            'Full name',
            userName,
          ),

          StudentUi.detail(
            'Email',
            userEmail,
          ),

          StudentUi.detail(
            'Phone',
            userPhone,
          ),

          StudentUi.detail(
            'Bio',
            userBio,
          ),
        ],
      ),
    );
  }

  // REUSABLE MENU ITEM
  Widget buildMenuItem({
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(17),
        decoration: StudentUi.card(),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.dark,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),

            const Text(
              '›',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 24,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ACTION BUTTONS
  Widget buildActions() {
    return Column(
      children: [
        Row(
          children: [
            StudentUi.button(
              'Edit profile',
              openEditProfile,
            ),
          ],
        ),

        const SizedBox(height: 16),

        buildMenuItem(
          title: 'My resources',
          subtitle: 'Your marketplace resource library',
          onTap: openMyResources,
        ),

        const SizedBox(height: 12),

        buildMenuItem(
          title: 'My account',
          subtitle: 'Update your account information',
          onTap: openEditProfile,
        ),

        const SizedBox(height: 20),

        Row(
          children: [
            StudentUi.button(
              isLoggingOut ? 'Logging out...' : 'Log out',
              isLoggingOut ? () {} : logout,
              filled: false,
            ),
          ],
        ),
      ],
    );
  }

  // MAIN SCREEN
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      // StudentMainScreen owns the bottom navbar.
      body: SafeArea(
        child: Obx(() {
          // Subscribe to changes in the real user profile.
          final profile = authController.userProfile;
          final name = profile['full_name'];

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StudentUi.title('My profile'),

                const SizedBox(height: 20),

                buildProfileHeader(),

                const SizedBox(height: 18),

                buildPersonalInformation(),

                const SizedBox(height: 18),

                buildActions(),

                const SizedBox(height: 25),
              ],
            ),
          );
        }),
      ),
    );
  }
}
