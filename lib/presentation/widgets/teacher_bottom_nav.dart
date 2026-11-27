
import 'package:flutter/material.dart';

import 'package:learnova/core/constants/app_assets.dart';
import 'package:learnova/core/theme/app_colors.dart';

class TeacherBottomNav extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const TeacherBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> navItems = [
      {
        'title': 'Dashboard',
        'icon': AppAssets.teacherDashboard,
      },
      {
        'title': 'Requests',
        'icon': AppAssets.teacherRequests,
      },
      {
        'title': 'Schedule',
        'icon': AppAssets.teacherSchedule,
      },
      {
        'title': 'Students',
        'icon': AppAssets.teacherStudents,
      },
      {
        'title': 'Profile',
        'icon': AppAssets.teacherProfile,
      },
    ];

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: 10,
          horizontal: 4,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(
              color: AppColors.border,
            ),
          ),
        ),
        child: Row(
          children: List.generate(navItems.length, (index) {
            final bool isSelected = selectedIndex == index;

            return Expanded(
              child: InkWell(
                onTap: () => onTap(index),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 6,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // CUSTOM PNG ICON
                      Image.asset(
                        navItems[index]['icon']!,
                        width: 23,
                        height: 23,
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.textSecondary,
                        fit: BoxFit.contain,
                      ),

                      const SizedBox(height: 6),

                      // LABEL
                      Text(
                        navItems[index]['title']!,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w400,
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
