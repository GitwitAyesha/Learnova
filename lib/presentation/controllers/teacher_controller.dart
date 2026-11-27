
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:learnova/data/models/teacher_booking_request_model.dart';
import 'package:learnova/data/models/teacher_session_model.dart';
import 'package:learnova/data/models/teacher_student_model.dart';
import 'package:learnova/data/repositories/teacher_repository_impl.dart';

class TeacherController extends GetxController {
  final TeacherRepositoryImpl repository =
  TeacherRepositoryImpl();

  // REQUESTS
  final RxInt selectedRequestTab = 0.obs;
  final RxBool isRequestsLoading = false.obs;
  final RxBool isUpdatingRequest = false.obs;
  final RxString requestError = ''.obs;

  static const List<String> requestTabs = [
    'Pending',
    'Accepted',
    'Rejected',
    'Completed',
  ];

  final RxList<TeacherBookingRequest> requests =
      <TeacherBookingRequest>[].obs;

  // EXISTING TEACHER SETTINGS
  final RxInt selectedStudentTab = 0.obs;
  final RxBool acceptingBookings = true.obs;
  final RxBool repeatWeekly = true.obs;
  final RxInt sessionLength = 60.obs;

  final Rx<DateTime> selectedDate =
      DateTime.now().obs;

  final RxString scheduleView = 'Month'.obs;

  final RxList<String> availableDays = <String>[
    'Mon',
    'Wed',
    'Sat',
    'Sun',
  ].obs;

  // Temporary schedule and student collections.
  // They will be populated through their APIs later.
  final RxList<TeacherSessionModel> sessions =
      <TeacherSessionModel>[].obs;

  final RxList<TeacherStudentModel> students =
      <TeacherStudentModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadRequests();
  }

  String formatTime(DateTime date) {
    final hour = date.hour % 12 == 0
        ? 12
        : date.hour % 12;

    final minute =
    date.minute.toString().padLeft(2, '0');

    final period =
    date.hour >= 12 ? 'PM' : 'AM';

    return '$hour:$minute $period';
  }

  String normalizeStatus(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return 'Accepted';
      case 'completed':
        return 'Completed';
      case 'rejected':
        return 'Rejected';
      case 'cancelled':
        return 'Cancelled';
      default:
        return 'Pending';
    }
  }

  // FETCH TEACHER'S REAL BOOKINGS
  Future<void> loadRequests() async {
    isRequestsLoading.value = true;
    requestError.value = '';

    try {
      final response = await repository.getBookings();

      final data = response.map((json) {
        final scheduledAt = DateTime.parse(
          json['scheduled_at'].toString(),
        ).toLocal();

        final duration =
        (json['duration_minutes'] as num).toInt();

        final studentId =
        (json['student_id'] as num).toInt();

        final endTime = scheduledAt.add(
          Duration(minutes: duration),
        );

        return TeacherBookingRequest(
          id: json['id'].toString(),

          // Booking API supplies student_id,
          // not the student's full name.
          name: 'Student #$studentId',
          initials: 'S',

          subject: 'Session request',

          date:
          '${scheduledAt.day}/${scheduledAt.month}',

          fullDate:
          '${scheduledAt.day}/${scheduledAt.month}/${scheduledAt.year}',

          time: formatTime(scheduledAt),
          endTime: formatTime(endTime),

          duration: '$duration min',
          sessionType: 'Online',

          notes: json['note']?.toString() ?? '',

          // No price in current BookingOut response.
          price: 0,

          avatarBackground:
          const Color(0xFFE0E7FF),
          avatarText:
          const Color(0xFF5145E8),

          education: '',
          skills: const [],

          status: normalizeStatus(
            json['status']?.toString() ?? 'pending',
          ),
        );
      }).toList();

      requests.assignAll(data);

      debugPrint(
        'REAL TEACHER REQUESTS LOADED: ${data.length}',
      );
    } catch (error) {
      requestError.value =
          error.toString().replaceFirst('Exception: ', '');

      debugPrint('TEACHER REQUESTS ERROR: $error');
    } finally {
      isRequestsLoading.value = false;
    }
  }

  List<TeacherBookingRequest> get filteredRequests {
    final selected =
    requestTabs[selectedRequestTab.value];

    return requests.where((request) {
      if (selected == 'Rejected') {
        // Existing backend stores cancelled bookings.
        return request.status == 'Rejected' ||
            request.status == 'Cancelled';
      }

      return request.status == selected;
    }).toList();
  }

  int countFor(String status) {
    return requests.where((request) {
      if (status == 'Rejected') {
        return request.status == 'Rejected' ||
            request.status == 'Cancelled';
      }

      return request.status == status;
    }).length;
  }

  // UPDATE REAL BOOKING STATUS
  Future<bool> updateRequest(
      String bookingId,
      String status,
      ) async {
    if (isUpdatingRequest.value) return false;

    final numericId = int.tryParse(bookingId);

    if (numericId == null) {
      requestError.value = 'Invalid booking ID';
      return false;
    }

    isUpdatingRequest.value = true;
    requestError.value = '';

    try {
      if (status == 'Accepted') {
        await repository.acceptBooking(numericId);
      } else if (status == 'Completed') {
        await repository.completeBooking(numericId);
      } else if (status == 'Rejected') {
        // Backend currently supports cancellation,
        // not a dedicated rejection status.
        await repository.cancelBooking(numericId);
      } else {
        throw Exception('Unsupported booking status');
      }

      await loadRequests();

      if (requestError.value.isNotEmpty) {
        throw Exception(requestError.value);
      }

      debugPrint(
        'BOOKING $bookingId UPDATED: $status',
      );

      return true;
    } catch (error) {
      requestError.value =
          error.toString().replaceFirst('Exception: ', '');

      debugPrint(
        'BOOKING UPDATE FAILED: $error',
      );

      return false;
    } finally {
      isUpdatingRequest.value = false;
    }
  }

  // EXISTING SCHEDULE METHODS
  void toggleDay(String day) {
    if (availableDays.contains(day)) {
      availableDays.remove(day);
    } else {
      availableDays.add(day);
    }
  }

  void changeMonth(int offset) {
    final current = selectedDate.value;

    selectedDate.value = DateTime(
      current.year,
      current.month + offset,
      1,
    );
  }

  void addOpenSlot(
      DateTime date,
      String from,
      String to,
      ) {
    sessions.add(
      TeacherSessionModel(
        id: DateTime.now()
            .microsecondsSinceEpoch
            .toString(),
        title: 'Open slot',
        subtitle: 'Local availability only',
        date: date,
        startTime: from,
        endTime: to,
        status: 'Open',
      ),
    );
  }

  void blockTime(
      DateTime date,
      String from,
      String to,
      String reason,
      ) {
    sessions.add(
      TeacherSessionModel(
        id: DateTime.now()
            .microsecondsSinceEpoch
            .toString(),
        title: reason,
        subtitle: 'Local block only',
        date: date,
        startTime: from,
        endTime: to,
        status: 'Blocked',
      ),
    );
  }
}
