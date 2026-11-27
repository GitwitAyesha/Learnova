
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:learnova/core/constants/app_assets.dart';
import 'package:learnova/core/theme/app_colors.dart';

import 'package:learnova/data/models/instructor_model.dart';
import 'package:learnova/data/models/student_resource_model.dart';

import 'package:learnova/presentation/controllers/auth_controller.dart';
import 'package:learnova/presentation/controllers/student_controller.dart';

import 'package:learnova/presentation/widgets/student_ui.dart';

import 'student_instructor_details_screen.dart';
import 'student_resource_details_screen.dart';

class StudentHomeScreen extends StatefulWidget {
  final VoidCallback? onExploreTap;
  final VoidCallback? onAiTap;
  final VoidCallback? onBookingsTap;
  final VoidCallback? onMarketplaceTap;
  final VoidCallback? onSearchTap;

  const StudentHomeScreen({
    super.key,
    this.onExploreTap,
    this.onAiTap,
    this.onBookingsTap,
    this.onMarketplaceTap,
    this.onSearchTap,
  });

  @override
  State<StudentHomeScreen> createState() =>
      _StudentHomeScreenState();
}

class _StudentHomeScreenState extends State<StudentHomeScreen> {
  final AuthController authController =
  Get.isRegistered<AuthController>()
      ? Get.find<AuthController>()
      : Get.put(AuthController());

  final StudentController studentController =
  Get.isRegistered<StudentController>()
      ? Get.find<StudentController>()
      : Get.put(StudentController());

  // REAL LOGGED-IN USER NAME
  String get studentName {
    final name = authController.userProfile['full_name']
        ?.toString()
        .trim() ??
        '';

    return name.isEmpty ? 'Student' : name;
  }

  // USER AVATAR INITIALS
  String get studentInitials {
    final name = studentName;

    if (name == 'Student') return 'S';

    final parts = name.split(RegExp(r'\s+'));

    if (parts.length == 1) {
      return parts.first[0].toUpperCase();
    }

    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  // NAVIGATION
  void openInstructor(InstructorModel instructor) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StudentInstructorDetailsScreen(
          instructor: instructor,
        ),
      ),
    );
  }

  void openResource(StudentResourceModel resource) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StudentResourceDetailsScreen(
          resource: resource,
        ),
      ),
    );
  }

  // COMMON SECTION TITLE
  Widget sectionHeading(
      String title,
      String action,
      VoidCallback? onTap,
      ) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppColors.dark,
            ),
          ),
        ),

        InkWell(
          onTap: onTap,
          child: Text(
            action,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  // FIGMA QUICK ACTIONS
  Widget quickAction({
    required String icon,
    required String title,
    required Color background,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              height: 55,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Image.asset(
                icon,
                height: 25,
                width: 25,
                fit: BoxFit.contain,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppColors.dark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // CATEGORY
  Widget categoryItem({
    required String title,
    required Color background,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 86,
        padding: const EdgeInsets.symmetric(
          horizontal: 8,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(13),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.dark,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // INSTRUCTOR CARD
  Widget instructorCard(InstructorModel instructor) {
    return InkWell(
      onTap: () => openInstructor(instructor),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: 185,
        padding: const EdgeInsets.all(14),
        decoration: StudentUi.card(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                StudentUi.avatar(instructor.initials),

                Row(
                  children: [
                    const Text(
                      '★',
                      style: TextStyle(
                        color: AppColors.studentOrangeDark,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(width: 3),
                    Text(
                      instructor.rating.toStringAsFixed(1),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 12),

            Text(
              instructor.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.dark,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              instructor.subject,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
            ),

            const SizedBox(height: 14),

            Text(
              'PKR ${instructor.hourlyRate} /session',
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // RESOURCE CARD
  Widget resourceCard(StudentResourceModel resource) {
    return InkWell(
      onTap: () => openResource(resource),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: 185,
        padding: const EdgeInsets.all(13),
        decoration: StudentUi.card(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 78,
              width: double.infinity,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.studentCyanSurface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                resource.format,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 10),

            StudentUi.pill(
              resource.type,
              color: AppColors.studentLavenderLight,
            ),

            const SizedBox(height: 9),

            Text(
              resource.title,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.dark,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              'by ${resource.author}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: Text(
                    'PKR ${resource.price}',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),

                Text(
                  '★ ${resource.rating}',
                  style: const TextStyle(
                    color: AppColors.studentOrangeDark,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // HEADER
  Widget buildHeader() {
    return Obx(() {
      final name = studentName;
      final initials = studentInitials;

      return Row(
        children: [
          StudentUi.avatar(initials),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Good morning',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.dark,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    });
  }

  // SEARCH
  Widget buildSearch() {
    return InkWell(
      onTap: widget.onSearchTap ?? widget.onExploreTap,
      child: Container(
        width: double.infinity,
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        decoration: StudentUi.card(),
        child: const Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Search teachers, subjects, resources',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }

  // AI BANNER
  Widget buildAiBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(19),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '✦ LEARNOVA AI',
            style: TextStyle(
              color: AppColors.white,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 9),

          const Text(
            'Plan your next project\nwith AI',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 23,
              height: 1.2,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 9),

          const Text(
            'Study help, project plans and\n'
                'instructor matches.',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 12,
              height: 1.4,
            ),
          ),

          const SizedBox(height: 15),

          InkWell(
            onTap: widget.onAiTap,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Ask AI',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // QUICK ACTION ROW
  Widget buildQuickActions() {
    return Row(
      children: [
        quickAction(
          icon: AppAssets.findTeacher,
          title: 'Find Teacher',
          background: AppColors.studentLavenderLight,
          onTap: widget.onSearchTap ??
              widget.onExploreTap ??
                  () {},
        ),

        const SizedBox(width: 9),

        quickAction(
          icon: AppAssets.bookSession,
          title: 'Book Session',
          background: AppColors.studentCyanLight,
          onTap: widget.onSearchTap ??
              widget.onExploreTap ??
                  () {},
        ),

        const SizedBox(width: 9),

        quickAction(
          icon: AppAssets.aiAssistant,
          title: 'AI Assistant',
          background: AppColors.studentLavenderLight,
          onTap: widget.onAiTap ?? () {},
        ),

        const SizedBox(width: 9),

        quickAction(
          icon: AppAssets.marketplace,
          title: 'Marketplace',
          background: AppColors.studentGreenLight,
          onTap: widget.onMarketplaceTap ?? () {},
        ),
      ],
    );
  }

  // UPCOMING BOOKING
  Widget buildUpcomingSession() {
    return Obx(() {
      final upcoming = studentController.bookings
          .where((booking) => booking.isUpcoming)
          .toList();

      if (upcoming.isEmpty) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: StudentUi.card(),
          child: const Text(
            'No upcoming sessions',
            style: TextStyle(
              color: AppColors.textSecondary,
            ),
          ),
        );
      }

      final booking = upcoming.first;

      return InkWell(
        onTap: widget.onBookingsTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: StudentUi.card(),
          child: Column(
            children: [
              Row(
                children: [
                  StudentUi.avatar(booking.initials),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          booking.instructorName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: AppColors.dark,
                          ),
                        ),

                        const SizedBox(height: 4),

                        StudentUi.subtitle(
                          '${booking.subject} · ${booking.duration}',
                        ),
                      ],
                    ),
                  ),

                  StudentUi.pill(
                    booking.status,
                    color: booking.status == 'Confirmed'
                        ? AppColors.studentGreenLight
                        : AppColors.studentYellowLight,
                  ),
                ],
              ),

              const SizedBox(height: 14),

              Wrap(
                spacing: 14,
                runSpacing: 8,
                children: [
                  StudentUi.subtitle(booking.dateLabel),
                  StudentUi.subtitle(booking.time),
                  StudentUi.subtitle(booking.type),
                ],
              ),
            ],
          ),
        ),
      );
    });
  }

  // CATEGORIES
  Widget buildCategories() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          categoryItem(
            title: 'Flutter',
            background: AppColors.studentLavenderLight,
            onTap: widget.onSearchTap ?? () {},
          ),

          const SizedBox(width: 12),

          categoryItem(
            title: 'Web Dev',
            background: AppColors.studentCyanLight,
            onTap: widget.onSearchTap ?? () {},
          ),

          const SizedBox(width: 12),

          categoryItem(
            title: 'Python',
            background: AppColors.studentGreenLight,
            onTap: widget.onSearchTap ?? () {},
          ),

          const SizedBox(width: 12),

          categoryItem(
            title: 'Data Science',
            background: AppColors.studentLavenderLight,
            onTap: widget.onSearchTap ?? () {},
          ),
        ],
      ),
    );
  }

  // RECOMMENDED INSTRUCTORS
  Widget buildInstructors() {
    return Obx(() {
      final instructors = studentController.instructors.take(4).toList();

      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: instructors.map((instructor) {
            return Padding(
              padding: const EdgeInsets.only(right: 12),
              child: instructorCard(instructor),
            );
          }).toList(),
        ),
      );
    });
  }

  // RECOMMENDED RESOURCES
  Widget buildResources() {
    return Obx(() {
      final resources = studentController.resources.take(4).toList();

      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: resources.map((resource) {
            return Padding(
              padding: const EdgeInsets.only(right: 12),
              child: resourceCard(resource),
            );
          }).toList(),
        ),
      );
    });
  }

  // MAIN SCREEN
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      // Bottom navbar is already in StudentMainScreen.
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                buildHeader(),

                const SizedBox(height: 20),

                buildSearch(),

                const SizedBox(height: 20),

                buildAiBanner(),

                const SizedBox(height: 23),

                buildQuickActions(),

                const SizedBox(height: 25),

                sectionHeading(
                  'Upcoming session',
                  'View all',
                  widget.onBookingsTap,
                ),

                const SizedBox(height: 13),

                buildUpcomingSession(),

                const SizedBox(height: 26),

                const Text(
                  'Categories',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.dark,
                  ),
                ),

                const SizedBox(height: 14),

                buildCategories(),

                const SizedBox(height: 26),

                sectionHeading(
                  'Recommended instructors',
                  'See all',
                  widget.onSearchTap ?? widget.onExploreTap,
                ),

                const SizedBox(height: 14),

                buildInstructors(),

                const SizedBox(height: 26),

                sectionHeading(
                  'Recommended resources',
                  'Marketplace',
                  widget.onMarketplaceTap,
                ),

                const SizedBox(height: 14),

                buildResources(),

                const SizedBox(height: 25),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
