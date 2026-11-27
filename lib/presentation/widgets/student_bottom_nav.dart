
import 'package:flutter/material.dart';
import 'package:learnova/core/theme/app_colors.dart';

class StudentBottomNav extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onTap;

  const StudentBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onTap,
  });

  // Reusable navigation item
  Widget navItem(
      IconData icon,
      String title,
      int index,
      ) {
    bool isSelected = selectedIndex == index;

    return Expanded(
      child: InkWell(
        onTap: () {
          onTap(index);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: 10,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary.withValues(alpha: 0.10)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  size: 23,
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.dark,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                title,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isSelected
                      ? FontWeight.bold
                      : FontWeight.normal,
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.dark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(
          top: BorderSide(
            color: AppColors.border,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            navItem(Icons.home_outlined, 'Home', 0),
            navItem(Icons.explore_outlined, 'Explore', 1),
            navItem(Icons.auto_awesome, 'AI', 2),
            navItem(Icons.calendar_month_outlined, 'Bookings', 3),
            navItem(Icons.person_outline, 'Profile', 4),
          ],
        ),
      ),
    );
  }
}
