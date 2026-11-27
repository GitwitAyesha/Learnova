
import 'package:flutter/material.dart';
import '../../../presentation/widgets/custom_button.dart';
import '../auth/role_selection_screen.dart';

import '../../../core/theme/app_colors.dart';
import '../../widgets/onboarding_page.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {

  final PageController _pageController = PageController();

  int currentIndex = 0;

  // Move to next page
  void nextPage() {
    if (currentIndex < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const RoleSelectionScreen(),
        ),
      );
    }
  }
  // Skip onboarding
  void skipPages() {
    _pageController.animateToPage(
      2,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 12,
          ),

          child: Column(
            children: [

              // Skip button
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const RoleSelectionScreen(),
                        ),
                      );
                    },
                    child: const Text('Skip'),
                  ),
                ],
              ),

              // Onboarding pages
              Expanded(
                child: PageView(
                  controller: _pageController,
                  onPageChanged: (index) {
                    setState(() {
                      currentIndex = index;
                    });
                  },

                  children: const [

                    OnboardingPage(
                      preview: TeacherPreview(),
                      title: 'Discover better learning opportunities',
                      description:
                      'Search verified instructors, study resources '
                          'and institute openings in one place.',
                    ),

                    OnboardingPage(
                      preview: ChatPreview(),
                      title: 'Connect with expert instructors',
                      description:
                      'Book a session, pay securely and message '
                          'your instructor without leaving the app.',
                    ),

                    OnboardingPage(
                      preview: AIPlannerPreview(),
                      title: 'Learn smarter with AI',
                      description:
                      'Get answers, project plans and instructor '
                          'matches tailored to your level and deadline.',
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 15),

              // Page indicators
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  3,
                      (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    height: 5,
                    width: currentIndex == index ? 18 : 6,
                    decoration: BoxDecoration(
                      color: currentIndex == index
                          ? AppColors.primary
                          : AppColors.border,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 25),

              // Next / Get Started button
              CustomButton(
                title: currentIndex == 2 ? 'Get Started' : 'Next',
                onTap: nextPage,
              ),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

// --------------------------------------------------
// FIRST SLIDE: TEACHER SEARCH PREVIEW
// --------------------------------------------------

class TeacherPreview extends StatelessWidget {
  const TeacherPreview({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xffE1E9FF),
            Color(0xffC9F8F4),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(22),
      ),

      child: Column(
        children: [

          // Search field
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              children: [
                Icon(Icons.search, size: 16, color: AppColors.textSecondary),
                SizedBox(width: 8),
                Text(
                  'Find tutor in Karachi',
                  style: TextStyle(fontSize: 11),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          teacherCard(
            'AR',
            'Ahmed Raza',
            'Flutter Development',
            'PKR 2,500',
            const Color(0xffB9BFFF),
          ),

          teacherCard(
            'SK',
            'Sara Khan',
            'UI/UX Design',
            'PKR 2,000',
            const Color(0xffB7F1F5),
          ),

          teacherCard(
            'AM',
            'Ayesha Malik',
            'Mathematics',
            'PKR 1,500',
            const Color(0xffBDF1D9),
          ),
        ],
      ),
    );
  }

  Widget teacherCard(
      String initials,
      String name,
      String subject,
      String price,
      Color avatarColor,
      ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 5,
          ),
        ],
      ),

      child: Row(
        children: [
          CircleAvatar(
            radius: 15,
            backgroundColor: avatarColor,
            child: Text(
              initials,
              style: const TextStyle(fontSize: 9),
            ),
          ),

          const SizedBox(width: 8),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  subject,
                  style: const TextStyle(
                    fontSize: 8,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          Text(
            price,
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// SECOND SLIDE: CHAT AND BOOKING PREVIEW
// --------------------------------------------------

class ChatPreview extends StatelessWidget {
  const ChatPreview({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xffE1E9FF),
            Color(0xffC9F8F4),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(22),
      ),

      child: Column(
        children: [

          const Row(
            children: [
              CircleAvatar(
                radius: 13,
                backgroundColor: Color(0xffB7F1F5),
                child: Text('SK', style: TextStyle(fontSize: 8)),
              ),
              SizedBox(width: 5),
              CircleAvatar(
                radius: 13,
                backgroundColor: Color(0xffB9BFFF),
                child: Text('AR', style: TextStyle(fontSize: 8)),
              ),
              SizedBox(width: 5),
              CircleAvatar(
                radius: 13,
                backgroundColor: Color(0xffBDF1D9),
                child: Text('HA', style: TextStyle(fontSize: 8)),
              ),
              SizedBox(width: 8),
              Text(
                'Online now',
                style: TextStyle(fontSize: 9),
              ),
            ],
          ),

          const SizedBox(height: 22),

          Align(
            alignment: Alignment.centerLeft,
            child: chatBubble(
              'Can we do Saturday at 6 PM?',
              AppColors.white,
              AppColors.dark,
            ),
          ),

          Align(
            alignment: Alignment.centerRight,
            child: chatBubble(
              'Yes, booking it now',
              AppColors.primary,
              AppColors.white,
            ),
          ),

          const SizedBox(height: 18),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(12),
            ),

            child: const Row(
              children: [
                Icon(
                  Icons.check_circle,
                  color: AppColors.success,
                  size: 23,
                ),

                SizedBox(width: 8),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Session confirmed',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Sat, 14 Nov · 6:00 PM · Online',
                        style: TextStyle(
                          fontSize: 8,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Teacher: Ahmed Raza',
                        style: TextStyle(fontSize: 8),
                      ),
                    ],
                  ),
                ),

                Text(
                  'PKR 2,500',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget chatBubble(String message, Color bgColor, Color textColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        message,
        style: TextStyle(
          fontSize: 9,
          color: textColor,
        ),
      ),
    );
  }
}

// --------------------------------------------------
// THIRD SLIDE: AI PROJECT PLANNER PREVIEW
// --------------------------------------------------

class AIPlannerPreview extends StatelessWidget {
  const AIPlannerPreview({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xffE1E9FF),
            Color(0xffC9F8F4),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(22),
      ),

      child: Column(
        children: [

          // AI project card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(14),
            ),

            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.auto_awesome,
                      color: AppColors.white,
                      size: 13,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'AI Project Planner',
                      style: TextStyle(
                        fontSize: 10,
                        color: AppColors.white,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 10),

                Text(
                  'Flutter e-commerce app, 6 weeks',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.white,
                  ),
                ),

                SizedBox(height: 8),

                Text(
                  '4 milestones     24 tasks',
                  style: TextStyle(
                    fontSize: 9,
                    color: AppColors.white,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          taskCard('1', 'Setup and UI foundations'),
          taskCard('2', 'State management with GetX'),

          const SizedBox(height: 10),

          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(12),
            ),

            child: const Row(
              children: [
                CircleAvatar(
                  radius: 13,
                  backgroundColor: Color(0xffB9BFFF),
                  child: Text(
                    'AR',
                    style: TextStyle(fontSize: 8),
                  ),
                ),

                SizedBox(width: 8),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Matched instructor: Ahmed Raza',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Great fit for your plan',
                        style: TextStyle(
                          fontSize: 8,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),

                Icon(
                  Icons.chevron_right,
                  size: 18,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget taskCard(String number, String task) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(10),
      ),

      child: Row(
        children: [
          CircleAvatar(
            radius: 11,
            backgroundColor: const Color(0xffD7F6F3),
            child: Text(
              number,
              style: const TextStyle(fontSize: 9),
            ),
          ),

          const SizedBox(width: 8),

          Expanded(
            child: Text(
              task,
              style: const TextStyle(fontSize: 9),
            ),
          ),
        ],
      ),
    );
  }
}
