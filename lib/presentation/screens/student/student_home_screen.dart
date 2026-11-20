
import 'package:flutter/material.dart';
import 'package:learnova/core/theme/app_colors.dart';
import 'package:learnova/presentation/widgets/student_bottom_nav.dart';
import 'package:learnova/presentation/screens/student/student_explore_screen.dart';
import 'package:learnova/presentation/screens/student/Booking_screen.dart';

class StudentHomeScreen extends StatefulWidget {
  const StudentHomeScreen({super.key});

  @override
  State<StudentHomeScreen> createState() =>
      _StudentHomeScreenState();
}

class _StudentHomeScreenState extends State<StudentHomeScreen> {
  int selectedIndex = 0;

  // QUICK ACTION
  Widget quickAction(
      IconData icon,
      String title,
      Color color,
      VoidCallback onTap,
      ) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          children: [
            Container(
              height: 55,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.dark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // SECTION HEADING
  Widget sectionHeading(String title, String action) {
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
          onTap: () {},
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

  // CATEGORY
  Widget categoryItem(IconData icon, String title, Color color) {
    return Column(
      children: [
        Container(
          width: 72,
          height: 65,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(icon, color: color, size: 30),
        ),
        const SizedBox(height: 7),
        Text(
          title,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.dark,
          ),
        ),
      ],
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
    return Container(
      width: 185,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 45,
                height: 45,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: avatarColor,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  initials,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.dark,
                  ),
                ),
              ),
              Row(
                children: [
                  const Icon(Icons.star, color: Colors.amber, size: 16),
                  const SizedBox(width: 3),
                  Text(rating),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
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
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'PKR $price /session',
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // RESOURCE CARD
  Widget resourceCard(
      String type,
      String title,
      String author,
      String price,
      String rating,
      Color color,
      IconData icon,
      ) {
    return Container(
      width: 185,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 75,
            width: double.infinity,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 35, color: color),
          ),
          const SizedBox(height: 10),
          Text(
            type,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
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
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'PKR $price',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              Row(
                children: [
                  const Icon(Icons.star, color: Colors.amber, size: 14),
                  Text(rating),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      // CHANGE 1: EXPLORE SCREEN CONNECTED HERE
      body: selectedIndex == 1
          ? const StudentExploreScreen()
          : SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. HEADER
                Row(
                  children: [
                    Container(
                      width: 45,
                      height: 45,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: Color(0xFFCFFAFE),
                        shape: BoxShape.circle,
                      ),
                      child: const Text(
                        'UT',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Good morning',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          'Usman Tariq',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // 2. SEARCH BAR
                TextField(
                  decoration: InputDecoration(
                    hintText:
                    'Search teachers, subjects, resources',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: AppColors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // 3. AI BANNER
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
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
                      const SizedBox(height: 8),
                      const Text(
                        'Plan your next project\nwith AI',
                        style: TextStyle(
                          color: AppColors.white,
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Study help, project plans and\n'
                            'instructor matches.',
                        style: TextStyle(
                          color: AppColors.white,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 14),
                      InkWell(
                        onTap: () {},
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius:
                            BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'Ask AI',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // 4. QUICK ACTIONS
                Row(
                  children: [
                    quickAction(
                      Icons.people_outline,
                      'Find Teacher',
                      AppColors.primary,
                          () {},
                    ),
                    const SizedBox(width: 8),
                    quickAction(
                      Icons.calendar_month,
                      'Book Session',
                      AppColors.secondary,
                          () {},
                    ),
                    const SizedBox(width: 8),
                    quickAction(
                      Icons.auto_awesome,
                      'AI Assistant',
                      AppColors.primary,
                          () {},
                    ),
                    const SizedBox(width: 8),
                    quickAction(
                      Icons.storefront,
                      'Marketplace',
                      AppColors.success,
                          () {},
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                // 5. UPCOMING SESSION
                sectionHeading('Upcoming session', 'View all'),
                const SizedBox(height: 14),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppColors.border,
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            alignment: Alignment.center,
                            decoration: const BoxDecoration(
                              color: Color(0xFFCFFAFE),
                              shape: BoxShape.circle,
                            ),
                            child: const Text(
                              'SK',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Sara Khan',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  'UI/UX Design · 60 min',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color:
                                    AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding:
                            const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFD1FAE5),
                              borderRadius:
                              BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'Confirmed',
                              style: TextStyle(
                                color: AppColors.success,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Row(
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 15,
                          ),
                          SizedBox(width: 5),
                          Text('Today'),
                          SizedBox(width: 12),
                          Icon(Icons.access_time, size: 16),
                          SizedBox(width: 5),
                          Text('6:00 PM'),
                          SizedBox(width: 12),
                          Icon(
                            Icons.videocam_outlined,
                            size: 16,
                          ),
                          SizedBox(width: 5),
                          Text('Online'),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // 6. CATEGORIES
                const Text(
                  'Categories',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 15),

                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      categoryItem(
                        Icons.phone_android,
                        'Flutter',
                        AppColors.primary,
                      ),
                      const SizedBox(width: 18),
                      categoryItem(
                        Icons.language,
                        'Web Development',
                        AppColors.secondary,
                      ),
                      const SizedBox(width: 18),
                      categoryItem(
                        Icons.code,
                        'Python',
                        AppColors.success,
                      ),
                      const SizedBox(width: 18),
                      categoryItem(
                        Icons.bar_chart,
                        'Data Science',
                        AppColors.primary,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // 7. RECOMMENDED INSTRUCTORS
                sectionHeading(
                  'Recommended instructors',
                  'See all',
                ),
                const SizedBox(height: 14),

                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      instructorCard(
                        'AR',
                        'Ahmed Raza',
                        'Flutter Development',
                        '2,500',
                        '4.9',
                        const Color(0xFFE0E7FF),
                      ),
                      const SizedBox(width: 12),
                      instructorCard(
                        'SK',
                        'Sara Khan',
                        'UI/UX Design',
                        '2,000',
                        '4.8',
                        const Color(0xFFCFFAFE),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // 8. RECOMMENDED RESOURCES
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
                        'Study Guide',
                        'Flutter State Management Cheat Sheet',
                        'Ahmed Raza',
                        '800',
                        '4.8',
                        AppColors.primary,
                        Icons.menu_book,
                      ),
                      const SizedBox(width: 12),
                      resourceCard(
                        'Notes',
                        'FSc Mathematics Notes, Part 1',
                        'Ayesha Malik',
                        '500',
                        '4.9',
                        AppColors.secondary,
                        Icons.description,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),
              ],
            ),
          ),
        ),
      ),

      // CHANGE 2: BOTTOM NAVIGATION SAME AS BEFORE
      bottomNavigationBar: StudentBottomNav(
        selectedIndex: selectedIndex,
        onTap: (index) {
          print("Clicked Index: $index");

          setState(() {
            selectedIndex = index;
          });

          print("Selected Index: $selectedIndex");
        },
      ),
    );
  }
}
