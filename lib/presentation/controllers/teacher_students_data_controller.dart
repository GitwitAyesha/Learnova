
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import 'package:learnova/data/repositories/teacher_repository_impl.dart';

// REAL STUDENT MODEL
class TeacherStudentRecord {
  final String fullName;
  final int studentId;
  final int totalBookings;
  final int pendingBookings;
  final int confirmedBookings;
  final int completedBookings;
  final DateTime? latestSession;

  const TeacherStudentRecord({
    required this.fullName,
    required this.studentId,
    required this.totalBookings,
    required this.pendingBookings,
    required this.confirmedBookings,
    required this.completedBookings,
    this.latestSession,
  });

  // REAL NAME FROM DATABASE
  String get displayName {
    final name = fullName.trim();

    return name.isEmpty
        ? 'Student #$studentId'
        : name;
  }

  // AVATAR INITIALS FROM REAL NAME
  String get initials {
    final words = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList();

    if (words.isEmpty) return 'S';

    if (words.length == 1) {
      return words.first[0].toUpperCase();
    }

    return '${words.first[0]}${words.last[0]}'
        .toUpperCase();
  }

  // ACTIVE WHEN BOOKING IS PENDING OR CONFIRMED
  bool get isActive =>
      pendingBookings > 0 || confirmedBookings > 0;
}

// GETX CONTROLLER
class TeacherStudentsDataController
    extends GetxController {

  final TeacherRepositoryImpl repository =
  TeacherRepositoryImpl();

  final RxList<TeacherStudentRecord> students =
      <TeacherStudentRecord>[].obs;

  final RxBool isLoading = false.obs;

  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadStudents();
  }

  // LOAD REAL STUDENTS FROM FASTAPI
  Future<void> loadStudents() async {
    if (isLoading.value) return;

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final response =
      await repository.getTeacherStudents();

      final List<TeacherStudentRecord> result =
      response.map((item) {

        final studentId = int.tryParse(
          item['student_id'].toString(),
        ) ??
            0;

        final totalBookings = int.tryParse(
          item['total_bookings'].toString(),
        ) ??
            0;

        final pendingBookings = int.tryParse(
          item['pending_bookings'].toString(),
        ) ??
            0;

        final confirmedBookings = int.tryParse(
          item['confirmed_bookings'].toString(),
        ) ??
            0;

        final completedBookings = int.tryParse(
          item['completed_bookings'].toString(),
        ) ??
            0;

        final latestSession = DateTime.tryParse(
          item['latest_session']?.toString() ?? '',
        )?.toLocal();

        return TeacherStudentRecord(
          studentId: studentId,
          fullName: item['full_name']?.toString() ?? '',
          totalBookings: totalBookings,
          pendingBookings: pendingBookings,
          confirmedBookings: confirmedBookings,
          completedBookings: completedBookings,
          latestSession: latestSession,
        );
      }).toList();

      // SORT STUDENTS BY LATEST SESSION
      result.sort((a, b) {
        if (a.latestSession == null &&
            b.latestSession == null) {
          return 0;
        }

        if (a.latestSession == null) return 1;
        if (b.latestSession == null) return -1;

        return b.latestSession!.compareTo(
          a.latestSession!,
        );
      });

      // UPDATE GETX OBSERVABLE LIST
      students.assignAll(result);

      debugPrint(
        'Teacher students loaded: ${result.length}',
      );

    } catch (error) {
      errorMessage.value =
          error.toString().replaceFirst(
            'Exception: ',
            '',
          );

      debugPrint(
        'Teacher students loading error: $error',
      );
    } finally {
      isLoading.value = false;
    }
  }

  // REAL TOTAL STUDENTS
  int get totalStudents => students.length;

  // REAL ACTIVE STUDENTS
  int get activeStudents {
    return students
        .where((student) => student.isActive)
        .length;
  }

  // STUDENTS WITH COMPLETED SESSIONS
  int get studentsWithCompletedSessions {
    return students
        .where(
          (student) => student.completedBookings > 0,
    )
        .length;
  }
}
