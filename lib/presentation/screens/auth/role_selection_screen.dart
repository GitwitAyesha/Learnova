import 'package:flutter/material.dart';

import 'login_screen.dart';
import 'signup_screen.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../presentation/widgets/custom_button.dart';

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  int selectedRole = 0;

  final List<String> roleNames = [
    'Student',
    'Teacher',
    'Institute',
  ];

  final List<String> roleDescriptions = [
    'Find instructors, book sessions, buy resources and learn with AI.',
    'Create your profile, take bookings and earn from sessions.',
    'Post requirements and hire qualified instructors.',
  ];

  final List<String> roleIcons = [
    AppAssets.student,
    AppAssets.teacher,
    AppAssets.institute,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const SizedBox(height: 15),

              // Back button
              InkWell(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Container(
                  height: 35,
                  width: 35,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.arrow_back_ios_new,
                    size: 16,
                  ),
                ),
              ),

              const SizedBox(height: 35),

              const Text(
                'How will you use\nLearnova?',
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                  height: 1.15,
                  color: AppColors.dark,
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                'Pick one to personalise your experience. '
                    'You can add another role later.',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),

              const SizedBox(height: 25),

              // Role cards
              ListView.builder(
                shrinkWrap: true,
                itemCount: roleNames.length,
                itemBuilder: (context, index) {
                  bool isSelected = selectedRole == index;

                  return InkWell(
                    onTap: () {
                      setState(() {
                        selectedRole = index;
                      });
                    },

                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(15),

                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xffEEF2FF)
                            : AppColors.white,

                        borderRadius: BorderRadius.circular(15),

                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.border,
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),

                      child: Row(
                        children: [

                          Container(
                            height: 45,
                            width: 45,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xffE0F2FE),
                              borderRadius: BorderRadius.circular(12),
                            ),

                            child: Image.asset(
                              roleIcons[index],
                              fit: BoxFit.contain,
                            ),
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [

                                Text(
                                  roleNames[index],
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.dark,
                                  ),
                                ),

                                const SizedBox(height: 5),

                                Text(
                                  roleDescriptions[index],
                                  style: const TextStyle(
                                    fontSize: 11,
                                    height: 1.4,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(width: 8),

                          Icon(
                            isSelected
                                ? Icons.radio_button_checked
                                : Icons.radio_button_off,
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.border,
                            size: 21,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),

              const Spacer(),

              // Continue button
              CustomButton(
                title: 'Continue as ${roleNames[selectedRole]}',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SignupScreen(
                        role: roleNames[selectedRole],
                      ),
                    ),
                  );
                },              ),
              const SizedBox(height: 18),

              Center(
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => LoginScreen(
                          role: roleNames[selectedRole],
                        ),
                      ),
                    );
                  },
                  child: const Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'Already have an account? ',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        TextSpan(
                          text: 'Log in',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 25),
            ],
          ),
        ),
      ),
    );
  }
}