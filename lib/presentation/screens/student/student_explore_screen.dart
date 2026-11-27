
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:learnova/core/theme/app_colors.dart';

import 'package:learnova/data/models/instructor_model.dart';
import 'package:learnova/data/models/student_resource_model.dart';

import 'package:learnova/presentation/controllers/student_controller.dart';
import 'package:learnova/presentation/widgets/student_ui.dart';

import 'instructor_search_screen.dart';
import 'student_instructor_details_screen.dart';
import 'student_resource_details_screen.dart';

class StudentExploreScreen extends StatefulWidget {
  final VoidCallback? onMarketplaceTap;

  const StudentExploreScreen({
    super.key,
    this.onMarketplaceTap,
  });

  @override
  State<StudentExploreScreen> createState() =>
      _StudentExploreScreenState();
}

class _StudentExploreScreenState
    extends State<StudentExploreScreen> {
  final StudentController studentController =
  Get.isRegistered<StudentController>()
      ? Get.find<StudentController>()
      : Get.put(StudentController());

  final TextEditingController searchController =
  TextEditingController();

  String selectedFilter = 'All';

  final List<String> filters = [
    'All',
    'Online',
    'In-person',
    'Top rated',
  ];

  final List<String> subjects = [
    'Flutter',
    'Web Dev',
    'Python',
    'Data Science',
    'UI/UX',
    'Mathematics',
    'English',
    'More',
  ];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // NAVIGATION
  void openSearch() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const InstructorSearchScreen(),
      ),
    );
  }

  void openInstructor(InstructorModel instructor) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => StudentInstructorDetailsScreen(
          instructor: instructor,
        ),
      ),
    );
  }

  void openResource(StudentResourceModel resource) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => StudentResourceDetailsScreen(
          resource: resource,
        ),
      ),
    );
  }

  // COMMON SECTION TITLE
  Widget sectionHeading(
      String title,
      String action,
      VoidCallback onTap,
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
              fontSize: 12,
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  // SEARCH BOX
  Widget buildSearch() {
    return InkWell(
      onTap: openSearch,
      child: Container(
        height: 49,
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        decoration: StudentUi.card(),
        alignment: Alignment.centerLeft,
        child: const Text(
          'Search instructors or subjects',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  // FILTER CHIPS
  Widget buildFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((filter) {
          final selected = selectedFilter == filter;

          return Padding(
            padding: const EdgeInsets.only(right: 9),
            child: InkWell(
              onTap: () {
                setState(() {
                  selectedFilter = filter;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.primary
                      : AppColors.white,
                  border: Border.all(
                    color: selected
                        ? AppColors.primary
                        : AppColors.border,
                  ),
                  borderRadius: BorderRadius.circular(23),
                ),
                child: Text(
                  filter,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: selected
                        ? AppColors.white
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // SUBJECT ITEM
  Widget subjectItem(
      String subject,
      int index,
      ) {
    final backgrounds = [
      AppColors.studentLavenderLight,
      AppColors.studentCyanLight,
      AppColors.studentGreenLight,
      AppColors.studentLavenderLight,
    ];

    return InkWell(
      onTap: openSearch,
      borderRadius: BorderRadius.circular(13),
      child: Column(
        children: [
          Container(
            height: 51,
            width: double.infinity,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: backgrounds[index % backgrounds.length],
              borderRadius: BorderRadius.circular(13),
            ),
            child: Text(
              subject == 'More' ? '•••' : subject[0],
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
          ),

          const SizedBox(height: 7),

          Text(
            subject,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.dark,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  // SUBJECT GRID
  Widget buildSubjects() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: subjects.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 14,
        crossAxisSpacing: 11,
        childAspectRatio: 0.98,
      ),
      itemBuilder: (context, index) {
        return subjectItem(
          subjects[index],
          index,
        );
      },
    );
  }

  // AI MATCH CARD
  Widget buildAiMatchCard(
      InstructorModel instructor,
      String match,
      ) {
    return InkWell(
      onTap: () => openInstructor(instructor),
      child: Container(
        margin: const EdgeInsets.only(top: 9),
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(13),
        ),
        child: Row(
          children: [
            StudentUi.avatar(
              instructor.initials,
              radius: 20,
            ),

            const SizedBox(width: 11),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    instructor.name,
                    style: const TextStyle(
                      color: AppColors.dark,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    instructor.skills.join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),

            StudentUi.pill(
              '$match fit',
              color: AppColors.studentGreenLight,
            ),
          ],
        ),
      ),
    );
  }

  // AI MATCHED SECTION
  Widget buildAiMatches() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.studentLavenderLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionHeading(
            '✦ Matched by AI',
            'See matches',
            openSearch,
          ),

          const SizedBox(height: 10),

          const Text(
            'For your goal: Build a Flutter e-commerce app '
                'in 6 weeks',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),

          const SizedBox(height: 10),

          Obx(() {
            final instructors =
            studentController.instructors.take(2).toList();

            return Column(
              children: List.generate(
                instructors.length,
                    (index) {
                  return buildAiMatchCard(
                    instructors[index],
                    index == 0 ? '98%' : '91%',
                  );
                },
              ),
            );
          }),
        ],
      ),
    );
  }

  // POPULAR INSTRUCTOR CARD
  Widget instructorCard(InstructorModel instructor) {
    return InkWell(
      onTap: () => openInstructor(instructor),
      borderRadius: BorderRadius.circular(17),
      child: Container(
        width: 180,
        padding: const EdgeInsets.all(14),
        decoration: StudentUi.card(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                StudentUi.avatar(instructor.initials),

                Text(
                  '★ ${instructor.rating.toStringAsFixed(1)}',
                  style: const TextStyle(
                    color: AppColors.studentOrangeDark,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Text(
              instructor.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.dark,
                fontSize: 13,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              instructor.subject,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),

            const SizedBox(height: 13),

            Text(
              'PKR ${instructor.hourlyRate} /session',
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // POPULAR INSTRUCTOR LIST
  Widget buildPopularInstructors() {
    return Obx(() {
      final instructors =
      studentController.instructors.take(4).toList();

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

  // RESOURCE CARD
  Widget resourceCard(StudentResourceModel resource) {
    return InkWell(
      onTap: () => openResource(resource),
      borderRadius: BorderRadius.circular(17),
      child: Container(
        width: 180,
        padding: const EdgeInsets.all(13),
        decoration: StudentUi.card(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              height: 75,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.studentCyanSurface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                resource.format,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),

            const SizedBox(height: 10),

            StudentUi.pill(
              resource.type,
              color: AppColors.studentLavenderLight,
            ),

            const SizedBox(height: 8),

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
                fontSize: 10,
              ),
            ),

            const SizedBox(height: 11),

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

  // RECOMMENDED RESOURCES
  Widget buildRecommendedResources() {
    return Obx(() {
      final resources =
      studentController.resources.take(4).toList();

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

  // INSTITUTE OPPORTUNITY CARD
  Widget opportunityCard({
    required String institute,
    required String position,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: StudentUi.card(),
      child: Row(
        children: [
          Container(
            width: 45,
            height: 45,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.studentLavenderLight,
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Text(
              'IN',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  institute,
                  style: const TextStyle(
                    color: AppColors.dark,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),

                const SizedBox(height: 5),

                StudentUi.subtitle(position),
              ],
            ),
          ),

          StudentUi.pill(
            'Hiring',
            color: AppColors.studentGreenLight,
          ),
        ],
      ),
    );
  }

  // INSTITUTE OPPORTUNITIES
  Widget buildOpportunities() {
    return Column(
      children: [
        opportunityCard(
          institute: 'Nexus Institute of Technology',
          position: 'Flutter Instructor · Karachi',
        ),

        opportunityCard(
          institute: 'Iqra Academy',
          position: 'Mathematics Teacher · Lahore',
        ),
      ],
    );
  }

  // MAIN SCREEN
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      // Bottom navbar is managed by StudentMainScreen.
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StudentUi.title('Explore'),

              const SizedBox(height: 17),

              buildSearch(),

              const SizedBox(height: 15),

              buildFilters(),

              const SizedBox(height: 24),

              sectionHeading(
                'Subjects',
                'See all',
                openSearch,
              ),

              const SizedBox(height: 15),

              buildSubjects(),

              const SizedBox(height: 22),

              buildAiMatches(),

              const SizedBox(height: 26),

              sectionHeading(
                'Popular instructors',
                'See all',
                openSearch,
              ),

              const SizedBox(height: 14),

              buildPopularInstructors(),

              const SizedBox(height: 26),

              sectionHeading(
                'Recommended resources',
                'Marketplace',
                widget.onMarketplaceTap ?? () {},
              ),

              const SizedBox(height: 14),

              buildRecommendedResources(),

              const SizedBox(height: 26),

              sectionHeading(
                'Institute opportunities',
                'See all',
                    () {
                  StudentUi.message(
                    context,
                    'Institute opportunities API not connected yet',
                  );
                },
              ),

              const SizedBox(height: 14),

              buildOpportunities(),

              const SizedBox(height: 25),
            ],
          ),
        ),
      ),
    );
  }
}
