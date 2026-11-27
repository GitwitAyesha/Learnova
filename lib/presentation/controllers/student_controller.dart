
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import 'package:learnova/data/models/instructor_model.dart';
import 'package:learnova/data/models/student_booking_model.dart';
import 'package:learnova/data/models/student_resource_model.dart';

import 'package:learnova/data/repositories/student_repository_impl.dart';

class StudentController extends GetxController {
  final StudentRepositoryImpl repository =
  StudentRepositoryImpl();

  // LOADING STATES
  final RxBool isInstructorsLoading = false.obs;
  final RxBool isResourcesLoading = false.obs;
  final RxBool isBookingsLoading = false.obs;
  final RxBool isCreatingBooking = false.obs;

  // ERROR STATES
  final RxString instructorError = ''.obs;
  final RxString resourceError = ''.obs;
  final RxString bookingError = ''.obs;

  // API DATA
  final RxList<InstructorModel> instructors =
      <InstructorModel>[].obs;

  final RxList<StudentResourceModel> resources =
      <StudentResourceModel>[].obs;

  final RxList<StudentBookingModel> bookings =
      <StudentBookingModel>[].obs;

  // LOCAL UI STATE
  final RxSet<String> savedInstructorIds =
      <String>{}.obs;

  final RxSet<String> purchasedResourceIds =
      <String>{}.obs;

  @override
  void onInit() {
    super.onInit();
    initializeStudentData();
  }

  Future<void> initializeStudentData() async {
    await Future.wait([
      loadInstructors(),
      loadResources(),
    ]);

    await loadBookings();
  }

  // INSTRUCTORS API
  Future<void> loadInstructors({
    String query = '',
  }) async {
    isInstructorsLoading.value = true;
    instructorError.value = '';

    try {
      final response = await repository.getInstructors(
        query: query,
      );

      final data = response.map((json) {
        return InstructorModel.fromApi(json);
      }).toList();

      instructors.assignAll(data);

      debugPrint(
        'INSTRUCTORS LOADED: ${data.length}',
      );
    } catch (error) {
      instructorError.value = error
          .toString()
          .replaceFirst('Exception: ', '');

      instructors.clear();

      debugPrint('INSTRUCTORS API ERROR: $error');
    } finally {
      isInstructorsLoading.value = false;
    }
  }

  // MARKETPLACE API
  Future<void> loadResources({
    String query = '',
  }) async {
    isResourcesLoading.value = true;
    resourceError.value = '';

    try {
      final response = await repository.getResources(
        query: query,
      );

      final data = response.map((json) {
        return StudentResourceModel.fromApi(json);
      }).toList();

      resources.assignAll(data);

      debugPrint(
        'RESOURCES LOADED: ${data.length}',
      );
    } catch (error) {
      resourceError.value = error
          .toString()
          .replaceFirst('Exception: ', '');

      resources.clear();

      debugPrint('RESOURCES API ERROR: $error');
    } finally {
      isResourcesLoading.value = false;
    }
  }

  // GET ONE INSTRUCTOR FROM API
  Future<InstructorModel> getInstructorDetails(
      int teacherId,
      ) async {
    final response = await repository.getInstructorDetails(
      teacherId,
    );

    return InstructorModel.fromApi(response);
  }

  // FIND TEACHER BY ID
  InstructorModel? findInstructor(int teacherId) {
    for (final instructor in instructors) {
      if (instructor.teacherId == teacherId) {
        return instructor;
      }
    }

    return null;
  }

  // REAL BOOKING HISTORY
  Future<void> loadBookings() async {
    isBookingsLoading.value = true;
    bookingError.value = '';

    try {
      final response = await repository.getBookings();

      final data = response.map((json) {
        final teacherId =
        (json['teacher_id'] as num).toInt();

        final instructor = findInstructor(teacherId);

        return StudentBookingModel.fromApi(
          json,
          instructorName: instructor?.name,
          subject: instructor?.subject,
        );
      }).toList();

      bookings.assignAll(data);

      debugPrint(
        'STUDENT BOOKINGS LOADED: ${data.length}',
      );
    } catch (error) {
      bookingError.value = error
          .toString()
          .replaceFirst('Exception: ', '');

      debugPrint('BOOKINGS API ERROR: $error');
    } finally {
      isBookingsLoading.value = false;
    }
  }

  // CREATE REAL BOOKING REQUEST
  Future<bool> createBooking({
    required int teacherId,
    required DateTime scheduledAt,
    required int durationMinutes,
    String? note,
  }) async {
    if (isCreatingBooking.value) return false;

    isCreatingBooking.value = true;
    bookingError.value = '';

    try {
      if (!scheduledAt.isAfter(DateTime.now())) {
        throw Exception(
          'Please select a future date and time.',
        );
      }

      if (durationMinutes < 15 ||
          durationMinutes > 240) {
        throw Exception(
          'Invalid session duration.',
        );
      }

      // POST /api/bookings
      final response = await repository.createBooking(
        teacherId: teacherId,
        scheduledAt: scheduledAt,
        durationMinutes: durationMinutes,
        note: note,
      );

      debugPrint(
        'BOOKING CREATED: ${response['id']}',
      );

      // RELOAD ACTUAL DATABASE RECORDS
      await loadBookings();

      return true;
    } catch (error) {
      bookingError.value = error
          .toString()
          .replaceFirst('Exception: ', '');

      debugPrint('CREATE BOOKING FAILED: $error');

      return false;
    } finally {
      isCreatingBooking.value = false;
    }
  }

  // FILTER BOOKING TABS
  List<StudentBookingModel> bookingsByTab(int tab) {
    return bookings.where((booking) {
      if (tab == 0) return booking.isUpcoming;

      if (tab == 1) return booking.isCompleted;

      return booking.isCancelled;
    }).toList();
  }

  // COMPATIBILITY WITH EXISTING SCREENS
  List<StudentBookingModel> byTab(int tab) {
    return bookingsByTab(tab);
  }

  // LEGACY DEMO BOOKING
  // Do not use this for real requests.
  void addBooking(StudentBookingModel booking) {
    if (!booking.isDemo) {
      throw StateError(
        'Real bookings must use createBooking()',
      );
    }

    bookings.insert(0, booking);
  }

  // CANCEL BOOKING THROUGH API
  Future<void> cancel(String bookingId) async {
    if (bookingId.startsWith('DEMO-')) {
      final index = bookings.indexWhere(
            (booking) => booking.id == bookingId,
      );

      if (index != -1) {
        bookings[index].status = 'Cancelled';
        bookings.refresh();
      }

      return;
    }

    final id = int.tryParse(bookingId);

    if (id == null) {
      throw Exception('Invalid booking ID.');
    }

    await repository.cancelBooking(id);

    await loadBookings();

    debugPrint('BOOKING CANCELLED: $id');
  }

  // RESCHEDULING REQUIRES BACKEND ENDPOINT
  void reschedule(
      String bookingId,
      String date,
      String time,
      ) {
    bookingError.value =
    'Rescheduling is not available yet.';

    debugPrint(
      'RESCHEDULE NOT SUPPORTED: $bookingId',
    );
  }

  // FAVOURITES - LOCAL STATE
  void toggleSaved(String instructorId) {
    if (savedInstructorIds.contains(instructorId)) {
      savedInstructorIds.remove(instructorId);
    } else {
      savedInstructorIds.add(instructorId);
    }
  }

  // PURCHASES MUST BE PAYMENT VERIFIED
  void markPurchased(String resourceId) {
    throw StateError(
      'Resource purchase must be verified by the backend.',
    );
  }
}
