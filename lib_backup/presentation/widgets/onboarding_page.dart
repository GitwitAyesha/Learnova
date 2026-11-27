import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class OnboardingPage extends StatelessWidget {
  final Widget preview;
  final String title;
  final String description;

  const OnboardingPage({
    super.key,
    required this.preview,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        Expanded(
          flex: 6,
          child: Center(
            child: preview,
          ),
        ),

        const SizedBox(height: 25),

        Text(
          title,
          style: const TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
            color: AppColors.dark,
          ),
        ),

        const SizedBox(height: 10),

        Text(
          description,
          style: const TextStyle(
            fontSize: 13,
            height: 1.5,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}