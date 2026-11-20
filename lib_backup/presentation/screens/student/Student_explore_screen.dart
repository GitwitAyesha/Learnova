
import 'package:flutter/material.dart';
import 'package:learnova/core/theme/app_colors.dart';
import 'package:learnova/presentation/screens/student/instructor/instructor_search_screen.dart';

class StudentExploreScreen extends StatefulWidget {
  const StudentExploreScreen({super.key});

  @override
  State<StudentExploreScreen> createState() =>
      _StudentExploreScreenState();
}

class _StudentExploreScreenState extends State<StudentExploreScreen> {

  // OPEN INSTRUCTOR SEARCH SCREEN
  void openInstructorSearch() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const InstructorSearchScreen(),
      ),
    );
  }

  // SUBJECT ITEM
  Widget subjectItem(
      IconData icon,
      String title,
      Color color,
      ) {
    return Expanded(
      child: InkWell(
        onTap: openInstructorSearch,
        child: Column(
          children: [
            Container(
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 23),
            ),
            const SizedBox(height: 6),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.dark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // SECTION HEADING
  Widget sectionHeading(
      String title,
      String action, {
        VoidCallback? onTap,
      }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: AppColors.dark,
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

  // AI MATCHED INSTRUCTOR
  Widget aiMatchCard(
      String initials,
      String name,
      String skills,
      String match,
      Color avatarColor,
      ) {
    return InkWell(
      onTap: openInstructorSearch,
      child: Container(
        margin: const EdgeInsets.only(top: 10),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: avatarColor,
                shape: BoxShape.circle,
              ),
              child: Text(
                initials,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    skills,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 9,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFD1FAE5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                match,
                style: const TextStyle(
                  color: AppColors.success,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // INSTRUCTOR CARD
  Widget instructorCard(
      String initials,
      String name,
      String subject,
      String price,
      String rating,
      Color avatarColor,
      ) {
    return InkWell(
      onTap: openInstructorSearch,
      child: Container(
        width: 185,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: avatarColor,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    initials,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                Row(
                  children: [
                    const Icon(
                      Icons.star,
                      color: Colors.amber,
                      size: 15,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      rating,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              name,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subject,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'PKR $price /session',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // RESOURCE CARD
  Widget resourceCard(
      String type,
      String title,
      String author,
      String price,
      IconData icon,
      ) {
    return Container(
      width: 185,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 75,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.secondary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: AppColors.primary,
              size: 30,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            type,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'by $author',
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'PKR $price',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // INSTITUTE OPPORTUNITY
  Widget instituteCard(
      String institute,
      String position,
      String city,
      ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.business_outlined,
              color: AppColors.primary,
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
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$position · $city',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 9,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFD1FAE5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'Hiring',
              style: TextStyle(
                color: AppColors.success,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // HEADER
              const Text(
                'Explore',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: AppColors.dark,
                ),
              ),

              const SizedBox(height: 16),

              // SEARCH - OPENS INSTRUCTOR SEARCH
              InkWell(
                onTap: openInstructorSearch,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.search,
                        color: AppColors.textSecondary,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Search instructors or subjects',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.tune,
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // SUBJECTS
              sectionHeading(
                'Subjects',
                'See all',
                onTap: openInstructorSearch,
              ),

              const SizedBox(height: 14),

              Row(
                children: [
                  subjectItem(
                    Icons.phone_android,
                    'Flutter',
                    AppColors.primary,
                  ),
                  const SizedBox(width: 10),
                  subjectItem(
                    Icons.language,
                    'Web Dev',
                    AppColors.secondary,
                  ),
                  const SizedBox(width: 10),
                  subjectItem(
                    Icons.code,
                    'Python',
                    AppColors.success,
                  ),
                  const SizedBox(width: 10),
                  subjectItem(
                    Icons.bar_chart,
                    'Data Science',
                    AppColors.primary,
                  ),
                ],
              ),

              const SizedBox(height: 16),

              Row(
                children: [
                  subjectItem(
                    Icons.brush_outlined,
                    'UI/UX',
                    AppColors.primary,
                  ),
                  const SizedBox(width: 10),
                  subjectItem(
                    Icons.calculate_outlined,
                    'Mathematics',
                    AppColors.success,
                  ),
                  const SizedBox(width: 10),
                  subjectItem(
                    Icons.menu_book,
                    'English',
                    AppColors.secondary,
                  ),
                  const SizedBox(width: 10),
                  subjectItem(
                    Icons.more_horiz,
                    'More',
                    AppColors.primary,
                  ),
                ],
              ),

              const SizedBox(height: 26),

              // AI MATCHES
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    sectionHeading(
                      '✦ Matched by AI',
                      'See matches',
                      onTap: openInstructorSearch,
                    ),

                    const SizedBox(height: 7),

                    const Text(
                      'For your goal: Build a Flutter e-commerce app in 6 weeks',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),

                    aiMatchCard(
                      'AR',
                      'Ahmed Raza',
                      'Flutter · GetX · Firebase',
                      '98% fit',
                      const Color(0xFFE0E7FF),
                    ),

                    aiMatchCard(
                      'BA',
                      'Bilal Ahmed',
                      'Flutter · REST APIs',
                      '91% fit',
                      const Color(0xFFD1FAE5),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 26),

              // POPULAR INSTRUCTORS
              sectionHeading(
                'Popular instructors',
                'See all',
                onTap: openInstructorSearch,
              ),

              const SizedBox(height: 14),

              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    instructorCard(
                      'AM',
                      'Ayesha Malik',
                      'Mathematics',
                      '1,500',
                      '4.9',
                      const Color(0xFFD1FAE5),
                    ),

                    const SizedBox(width: 12),

                    instructorCard(
                      'AR',
                      'Ahmed Raza',
                      'Flutter Development',
                      '2,500',
                      '4.9',
                      const Color(0xFFE0E7FF),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 26),

              // RECOMMENDED RESOURCES
              sectionHeading(
                'Recommended resources',
                'Marketplace',
              ),

              const SizedBox(height: 14),

              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    resourceCard(
                      'UI Template',
                      'Mobile UI Kit for Fintech Apps',
                      'Sara Khan',
                      '1,500',
                      Icons.layers_outlined,
                    ),

                    const SizedBox(width: 12),

                    resourceCard(
                      'Practice',
                      'IELTS Writing Practice Set',
                      'Fatima Noor',
                      '600',
                      Icons.description_outlined,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 26),

              // INSTITUTE OPPORTUNITIES
              sectionHeading(
                'Institute opportunities',
                'See all',
              ),

              const SizedBox(height: 14),

              instituteCard(
                'Nexus Institute of Technology',
                'Flutter Instructor',
                'Karachi',
              ),

              instituteCard(
                'Iqra Academy',
                'Mathematics Teacher',
                'Lahore',
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
