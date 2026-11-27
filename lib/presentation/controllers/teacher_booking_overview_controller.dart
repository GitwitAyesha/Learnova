
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import 'package:learnova/data/repositories/teacher_repository_impl.dart';

class TeacherBookingOverviewController extends GetxController {

  int get totalBookings => bookings.length;

  int get totalStudents {
    return bookings
        .where((booking) => booking['student_id'] != null)
        .map((booking) => booking['student_id'].toString())
        .toSet()
        .length;
  }

  double get completionRate {
    final finished = completedCount + cancelledCount;

    if (finished == 0) return 0;

    return (completedCount / finished) * 100;
  }

  double get cancellationRate {
    if (totalBookings == 0) return 0;

    return (cancelledCount / totalBookings) * 100;
  }

  int get sessionsThisWeek {
    final now = DateTime.now();

    final weekStart = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(
      Duration(days: now.weekday - 1),
    );

    final weekEnd = weekStart.add(
      const Duration(days: 7),
    );

    return bookings.where((booking) {
      final date = bookingDate(booking);

      if (date == null) return false;

      final status =
      booking['status']?.toString().toLowerCase();

      return !date.isBefore(weekStart) &&
          date.isBefore(weekEnd) &&
          (status == 'confirmed' || status == 'completed');
    }).length;
  }

  final TeacherRepositoryImpl repository =
  TeacherRepositoryImpl();

  final RxList<Map<String, dynamic>> bookings =
      <Map<String, dynamic>>[].obs;

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadBookings();
  }

  // FETCH REAL TEACHER BOOKINGS
  Future<void> loadBookings() async {
    if (isLoading.value) return;

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final response = await repository.getBookings();
      bookings.assignAll(response);
    } catch (error) {
      errorMessage.value =
          error.toString().replaceFirst('Exception: ', '');

      debugPrint('Teacher bookings error: $error');
    } finally {
      isLoading.value = false;
    }
  }

  // COUNT BY STATUS
  int countStatus(String status) {
    return bookings.where((booking) {
      return booking['status']
          ?.toString()
          .toLowerCase() ==
          status.toLowerCase();
    }).length;
  }

  int get pendingCount => countStatus('pending');

  int get confirmedCount => countStatus('confirmed');

  int get completedCount => countStatus('completed');

  int get cancelledCount => countStatus('cancelled');

  // UPCOMING CONFIRMED SESSIONS
  List<Map<String, dynamic>> get upcomingSessions {
    final now = DateTime.now();

    final result = bookings.where((booking) {
      final date = bookingDate(booking);

      return booking['status'] == 'confirmed' &&
          date != null &&
          date.isAfter(now);
    }).toList();

    result.sort((first, second) {
      return bookingDate(first)!.compareTo(
        bookingDate(second)!,
      );
    });

    return result;
  }

  // PARSE DATABASE DATE
  DateTime? bookingDate(Map<String, dynamic> booking) {
    final value = booking['scheduled_at']?.toString();

    if (value == null) return null;

    return DateTime.tryParse(value)?.toLocal();
  }

  // GET CONFIRMED SESSIONS FOR SELECTED DAY
  List<Map<String, dynamic>> sessionsForDate(DateTime date) {
    final result = bookings.where((booking) {
      final bookingTime = bookingDate(booking);

      if (bookingTime == null) return false;

      return booking['status'] == 'confirmed' &&
          bookingTime.year == date.year &&
          bookingTime.month == date.month &&
          bookingTime.day == date.day;
    }).toList();

    result.sort((a, b) {
      return bookingDate(a)!.compareTo(bookingDate(b)!);
    });

    return result;
  }

  // TIME FORMATTING
  String formatTime(DateTime date) {
    final hour = date.hour % 12 == 0
        ? 12
        : date.hour % 12;

    final minute = date.minute.toString().padLeft(2, '0');

    final period = date.hour >= 12 ? 'PM' : 'AM';

    return '$hour:$minute $period';
  }

  String formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String bookingTime(Map<String, dynamic> booking) {
    final date = bookingDate(booking);

    if (date == null) return 'Unknown time';

    return formatTime(date);
  }

  String bookingDuration(Map<String, dynamic> booking) {
    return '${booking['duration_minutes'] ?? 0} min';
  }
}
