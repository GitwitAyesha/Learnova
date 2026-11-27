
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:learnova/core/theme/app_colors.dart';

import 'package:learnova/presentation/controllers/auth_controller.dart';
import 'package:learnova/presentation/controllers/teacher_controller.dart';

import 'package:learnova/presentation/screens/auth/login_screen.dart';
import 'package:learnova/presentation/screens/shared/edit_profile_screen.dart';
import 'package:learnova/presentation/controllers/teacher_booking_overview_controller.dart';
import 'teacher_create_listing_screen.dart';
import 'package:learnova/presentation/controllers/teacher_students_data_controller.dart';

class TeacherProfileScreen extends StatefulWidget {
  const TeacherProfileScreen({super.key});

  @override
  State<TeacherProfileScreen> createState() =>
      _TeacherProfileScreenState();
}

class _TeacherProfileScreenState
    extends State<TeacherProfileScreen> {
  final AuthController authController =
  Get.find<AuthController>();

  bool isLoggingOut = false;

  // REAL LOGGED-IN TEACHER DATA
  String get fullName {
    final name = authController.userProfile['full_name']
        ?.toString()
        .trim() ??
        '';

    return name.isEmpty ? 'Teacher' : name;
  }

  String get email {
    return authController.userProfile['email']
        ?.toString() ??
        '';
  }

  String get phone {
    final value = authController.userProfile['phone']
        ?.toString()
        .trim() ??
        '';

    return value.isEmpty ? 'Not provided' : value;
  }

  String get bio {
    final value = authController.userProfile['bio']
        ?.toString()
        .trim() ??
        '';

    return value.isEmpty ? 'Not provided' : value;
  }

  String get expertise {
    final value = authController.userProfile['expertise']
        ?.toString()
        .trim() ??
        '';

    return value.isEmpty ? 'Not provided' : value;
  }

  String get hourlyRate {
    final value = authController.userProfile['hourly_rate'];

    if (value == null) {
      return 'Not provided';
    }

    final rate = num.tryParse(value.toString());

    if (rate == null || rate <= 0) {
      return 'Not provided';
    }

    return 'PKR ${rate.toStringAsFixed(0)}';
  }

  // AVATAR INITIALS
  String get initials {
    final words = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList();

    if (words.isEmpty) return 'T';

    if (words.length == 1) {
      return words.first[0].toUpperCase();
    }

    return '${words.first[0]}${words.last[0]}'
        .toUpperCase();
  }

  // EDIT PROFILE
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

  // CREATE MARKETPLACE LISTING
  Future<void> openCreateListing() async {
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const TeacherCreateListingScreen(),
      ),
    );

    if (!mounted) return;

    if (created == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Marketplace listing published successfully',
          ),
        ),
      );
    }
  }

  // LOGOUT
  Future<void> logout() async {
    if (isLoggingOut) return;

    // STEP 1: CONFIRM LOGOUT
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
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
        );
      },
    );

    if (!mounted || confirmed != true) return;

    setState(() {
      isLoggingOut = true;
    });

    try {
      // STEP 2: CLEAR AUTH SESSION
      await authController.logout();

      if (!mounted) return;

      // STEP 3: CLEAR TEACHER CACHED DATA
      if (Get.isRegistered<TeacherBookingOverviewController>()) {
        Get.delete<TeacherBookingOverviewController>();
      }

      if (Get.isRegistered<TeacherController>()) {
        Get.delete<TeacherController>();
      }

      if (Get.isRegistered<TeacherStudentsDataController>()) {
        Get.delete<TeacherStudentsDataController>();
      }

      // STEP 4: NAVIGATE TO LOGIN
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const LoginScreen(
            role: 'Teacher',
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

  // REUSABLE SECTION CARD
  Widget buildSection({
    required String title,
    required Widget child,
    String status = '',
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: AppColors.teacherBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.teacherDark,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              if (status.isNotEmpty)
                Text(
                  status,
                  style: const TextStyle(
                    color: AppColors.teacherPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                ),
            ],
          ),

          const SizedBox(height: 17),

          child,
        ],
      ),
    );
  }

  // REUSABLE DETAIL ROW
  Widget detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.teacherMuted,
              fontSize: 11,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            value,
            style: const TextStyle(
              color: AppColors.teacherDark,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // PROFILE HEADER
  Widget buildProfileHeader() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: AppColors.teacherBorder,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 31,
            backgroundColor:
            AppColors.teacherPurpleLight,
            child: Text(
              initials,
              style: const TextStyle(
                color: AppColors.teacherPrimary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fullName,
                  style: const TextStyle(
                    color: AppColors.teacherDark,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  email,
                  style: const TextStyle(
                    color: AppColors.teacherMuted,
                    fontSize: 11,
                  ),
                ),

                const SizedBox(height: 8),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.teacherPurpleLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Instructor',
                    style: TextStyle(
                      color: AppColors.teacherPrimary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 1. BASIC INFORMATION
  Widget buildBasicInformation() {
    return buildSection(
      title: '1. Basic information',
      status: 'Editable',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          detailRow('Full name', fullName),
          detailRow('Email', email),
          detailRow('Phone', phone),
          detailRow('About', bio),

          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: openEditProfile,
              child: const Text('Edit information'),
            ),
          ),
        ],
      ),
    );
  }

  // 2. SUBJECTS AND SKILLS
  Widget buildSubjects() {
    return buildSection(
      title: '2. Subjects and skills',
      status: 'Editable',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          detailRow('Expertise', expertise),

          const Text(
            'Your expertise is shown to students '
                'when they browse instructors.',
            style: TextStyle(
              color: AppColors.teacherMuted,
              fontSize: 11,
              height: 1.5,
            ),
          ),

          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: openEditProfile,
              child: const Text('Update expertise'),
            ),
          ),
        ],
      ),
    );
  }

  // 3. QUALIFICATIONS
  Widget buildQualifications() {
    return buildSection(
      title: '3. Qualifications',
      status: 'Not configured',
      child: const Text(
        'Qualification records are not yet supported '
            'by the current backend.',
        style: TextStyle(
          color: AppColors.teacherMuted,
          fontSize: 12,
          height: 1.5,
        ),
      ),
    );
  }

  // 4. EXPERIENCE
  Widget buildExperience() {
    return buildSection(
      title: '4. Experience',
      status: 'Not configured',
      child: const Text(
        'Teaching experience can be added after '
            'the backend profile fields are implemented.',
        style: TextStyle(
          color: AppColors.teacherMuted,
          fontSize: 12,
          height: 1.5,
        ),
      ),
    );
  }

  // 5. PRICING
  Widget buildPricing() {
    return buildSection(
      title: '5. Pricing',
      status: 'Editable',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          detailRow(
            'Hourly rate (60 min)',
            hourlyRate,
          ),

          const Text(
            'This is the rate students see in Explore. '
                'Payment processing is not connected yet.',
            style: TextStyle(
              color: AppColors.teacherMuted,
              fontSize: 11,
              height: 1.5,
            ),
          ),

          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: openEditProfile,
              child: const Text('Update pricing'),
            ),
          ),
        ],
      ),
    );
  }

  // 6. AVAILABILITY
  Widget buildAvailability() {
    return buildSection(
      title: '6. Availability',
      status: 'Local only',
      child: const Text(
        'Availability settings are not saved to '
            'the backend yet. Existing bookings are '
            'available through the booking API.',
        style: TextStyle(
          color: AppColors.teacherMuted,
          fontSize: 12,
          height: 1.5,
        ),
      ),
    );
  }

  // 7. LANGUAGES
  Widget buildLanguages() {
    return buildSection(
      title: '7. Languages',
      status: 'Not configured',
      child: const Text(
        'Teaching languages will be available '
            'after backend support is added.',
        style: TextStyle(
          color: AppColors.teacherMuted,
          fontSize: 12,
          height: 1.5,
        ),
      ),
    );
  }

  // ACTION BUTTONS
  Widget buildActions() {
    return Column(
      children: [
        // EDIT PROFILE
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: openEditProfile,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.teacherPrimary,
              foregroundColor: AppColors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Edit teacher profile'),
          ),
        ),

        const SizedBox(height: 12),

        // NEW: SELL A RESOURCE
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton(
            onPressed: openCreateListing,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.teacherPrimary,
              side: const BorderSide(
                color: AppColors.teacherPrimary,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Sell a resource'),
          ),
        ),

        const SizedBox(height: 12),

        // LOGOUT
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton(
            onPressed: isLoggingOut ? null : logout,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.teacherRed,
              side: const BorderSide(
                color: AppColors.teacherBorder,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: isLoggingOut
                ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
              ),
            )
                : const Text('Log out'),
          ),
        ),
      ],
    );
  }

  // MAIN SCREEN
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.teacherBackground,

      // Bottom navbar stays in TeacherMainScreen.
      body: SafeArea(
        child: Obx(() {
          // Read reactive profile data from GetX.
          final profileName =
          authController.userProfile['full_name'];

          return SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'My teacher profile',
                  style: TextStyle(
                    color: AppColors.teacherDark,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 18),

                buildProfileHeader(),

                const SizedBox(height: 18),

                buildBasicInformation(),

                const SizedBox(height: 14),

                buildSubjects(),

                const SizedBox(height: 14),

                buildQualifications(),

                const SizedBox(height: 14),

                buildExperience(),

                const SizedBox(height: 14),

                buildPricing(),

                const SizedBox(height: 14),

                buildAvailability(),

                const SizedBox(height: 14),

                buildLanguages(),

                const SizedBox(height: 22),

                buildActions(),

                const SizedBox(height: 20),
              ],
            ),
          );
        }),
      ),
    );
  }
}
