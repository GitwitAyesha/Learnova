
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:learnova/core/theme/app_colors.dart';
import 'package:learnova/presentation/controllers/teacher_students_data_controller.dart';

class TeacherStudentsScreen extends StatefulWidget {
  const TeacherStudentsScreen({super.key});

  @override
  State<TeacherStudentsScreen> createState() =>
      _TeacherStudentsScreenState();
}

class _TeacherStudentsScreenState
    extends State<TeacherStudentsScreen> {

  // REAL API CONTROLLER
  final TeacherStudentsDataController studentsController =
  Get.isRegistered<TeacherStudentsDataController>()
      ? Get.find<TeacherStudentsDataController>()
      : Get.put(TeacherStudentsDataController());

  // 0 = Active, 1 = Past
  int selectedTab = 0;

  // GET STUDENTS BASED ON TAB
  List<TeacherStudentRecord> getFilteredStudents() {
    final allStudents = studentsController.students;

    if (selectedTab == 0) {
      return allStudents
          .where((student) => student.isActive)
          .toList();
    }

    // Past = Students who have completed sessions
    return allStudents
        .where((student) => student.completedBookings > 0)
        .toList();
  }

  // LAST SESSION DATE
  String formatLastSession(DateTime? date) {
    if (date == null) {
      return 'No session date';
    }

    final now = DateTime.now();

    final today = DateTime(
      now.year,
      now.month,
      now.day,
    );

    final sessionDay = DateTime(
      date.year,
      date.month,
      date.day,
    );

    final difference = today.difference(sessionDay).inDays;

    if (difference == 0) {
      return 'Today';
    }

    if (difference == 1) {
      return 'Yesterday';
    }

    if (difference > 1 && difference < 7) {
      return '$difference days ago';
    }

    if (difference < 0) {
      return '${date.day}/${date.month}/${date.year}';
    }

    return '${date.day}/${date.month}/${date.year}';
  }

  // REUSABLE TAB
  Widget buildTab({
    required String title,
    required int count,
    required int index,
  }) {
    final isSelected = selectedTab == index;

    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            selectedTab = index;
          });
        },
        child: Container(
          height: 50,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isSelected
                    ? AppColors.teacherPrimary
                    : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Text(
            '$title $count',
            style: TextStyle(
              color: isSelected
                  ? AppColors.teacherPrimary
                  : AppColors.teacherMuted,
              fontSize: 13,
              fontWeight: isSelected
                  ? FontWeight.w700
                  : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  // STUDENT CARD — FIGMA STYLE
  Widget buildStudentCard(
      TeacherStudentRecord student,
      int index,
      ) {
    final avatarColors = [
      AppColors.teacherPurpleLight,
      AppColors.teacherCyanLight,
      AppColors.teacherAvatarYellow,
      AppColors.teacherGreenLight,
    ];

    final avatarColor =
    avatarColors[index % avatarColors.length];

    final name = student.displayName;

    // Backend currently provides student ID, not name.
    final initials = student.initials;

    final sessionCount = student.totalBookings;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 15,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: AppColors.teacherBorder,
        ),
      ),
      child: Row(
        children: [

          // AVATAR
          CircleAvatar(
            radius: 25,
            backgroundColor: avatarColor,
            child: Text(
              initials,
              style: const TextStyle(
                color: AppColors.teacherDark,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),

          const SizedBox(width: 13),

          // STUDENT DETAILS
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.teacherDark,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 5),

                // No subject field in current booking API
                Text(
                  selectedTab == 0
                      ? 'Active student'
                      : 'Past student',
                  style: const TextStyle(
                    color: AppColors.teacherPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  '$sessionCount ${sessionCount == 1 ? 'booking' : 'bookings'}'
                      ' · Last session ${formatLastSession(student.latestSession)}',
                  maxLines: 2,
                  style: const TextStyle(
                    color: AppColors.teacherMuted,
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  '${student.confirmedBookings} confirmed'
                      ' · ${student.completedBookings} completed',
                  style: const TextStyle(
                    color: AppColors.teacherMuted,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // LOADING / ERROR / STUDENT LIST
  Widget buildStudentsList() {
    return Obx(() {

      // LOADING
      if (studentsController.isLoading.value &&
          studentsController.students.isEmpty) {
        return const Expanded(
          child: Center(
            child: CircularProgressIndicator(
              color: AppColors.teacherPrimary,
            ),
          ),
        );
      }

      // API ERROR
      if (studentsController.errorMessage.value.isNotEmpty &&
          studentsController.students.isEmpty) {
        return Expanded(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(25),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: AppColors.teacherMuted,
                    size: 35,
                  ),

                  const SizedBox(height: 12),

                  Text(
                    studentsController.errorMessage.value,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.teacherMuted,
                      fontSize: 13,
                    ),
                  ),

                  const SizedBox(height: 12),

                  TextButton(
                    onPressed: studentsController.loadStudents,
                    child: const Text('Try again'),
                  ),
                ],
              ),
            ),
          ),
        );
      }

      final filteredStudents = getFilteredStudents();

      // EMPTY DATA
      if (filteredStudents.isEmpty) {
        return Expanded(
          child: Center(
            child: Text(
              selectedTab == 0
                  ? 'No active students found'
                  : 'No past students found',
              style: const TextStyle(
                color: AppColors.teacherDark,
                fontSize: 13,
              ),
            ),
          ),
        );
      }

      // REAL STUDENTS
      return Expanded(
        child: RefreshIndicator(
          color: AppColors.teacherPrimary,
          onRefresh: studentsController.loadStudents,
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(
              16, 18, 16, 20,
            ),
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: filteredStudents.length,
            itemBuilder: (context, index) {
              final student = filteredStudents[index];

              return buildStudentCard(student, index);
            },
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.teacherBackground,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // SCREEN HEADING
            const Padding(
              padding: EdgeInsets.fromLTRB(
                11, 18, 16, 15,
              ),
              child: Text(
                'Students',
                style: TextStyle(
                  color: AppColors.teacherDark,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),

            const SizedBox(height: 4),

            // ACTIVE / PAST TABS
            Obx(() {
              return Container(
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: AppColors.teacherBorder,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    buildTab(
                      title: 'Active',
                      count: studentsController.activeStudents,
                      index: 0,
                    ),

                    buildTab(
                      title: 'Past',
                      count: studentsController
                          .studentsWithCompletedSessions,
                      index: 1,
                    ),
                  ],
                ),
              );
            }),

            // STUDENTS FROM API
            buildStudentsList(),
          ],
        ),
      ),
    );
  }
}
