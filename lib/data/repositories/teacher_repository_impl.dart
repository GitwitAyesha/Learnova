
import 'package:learnova/core/services/learnova_api_client.dart';

class TeacherRepositoryImpl {
  final LearnovaApiClient api = LearnovaApiClient();

  // GET REAL TEACHER BOOKINGS
  Future<List<Map<String, dynamic>>> getBookings() async {
    final response = await api.get('/api/bookings');

    return (response as List)
        .map(
          (item) => Map<String, dynamic>.from(item as Map),
    )
        .toList();
  }

  // ACCEPT STUDENT BOOKING
  Future<Map<String, dynamic>> acceptBooking(
      int bookingId,
      ) async {
    final response = await api.patch(
      '/api/bookings/$bookingId/status',
      {},
      query: {
        'status': 'confirmed',
      },
    );

    return Map<String, dynamic>.from(response as Map);
  }

  // CANCEL BOOKING
  Future<Map<String, dynamic>> cancelBooking(
      int bookingId,
      ) async {
    final response = await api.patch(
      '/api/bookings/$bookingId/status',
      {},
      query: {
        'status': 'cancelled',
      },
    );

    return Map<String, dynamic>.from(response as Map);
  }

  // COMPLETE CONFIRMED SESSION
  Future<Map<String, dynamic>> completeBooking(
      int bookingId,
      ) async {
    final response = await api.patch(
      '/api/bookings/$bookingId/status',
      {},
      query: {
        'status': 'completed',
      },
    );

    return Map<String, dynamic>.from(response as Map);
  }

  // GET REAL STUDENTS WITH THEIR NAMES
  Future<List<Map<String, dynamic>>> getTeacherStudents() async {
    final response = await api.get(
      '/api/users/teacher/students',
    );

    return (response as List)
        .map(
          (item) => Map<String, dynamic>.from(item as Map),
    )
        .toList();
  }

  // UPDATE TEACHER PROFILE
  Future<Map<String, dynamic>> updateProfile({
    String? fullName,
    String? phone,
    String? bio,
    String? expertise,
    int? hourlyRate,
  }) async {
    final body = <String, dynamic>{};

    if (fullName != null) {
      body['full_name'] = fullName;
    }

    if (phone != null) {
      body['phone'] = phone;
    }

    if (bio != null) {
      body['bio'] = bio;
    }

    if (expertise != null) {
      body['expertise'] = expertise;
    }

    if (hourlyRate != null) {
      body['hourly_rate'] = hourlyRate;
    }

    final response = await api.patch(
      '/api/users/me',
      body,
    );

    return Map<String, dynamic>.from(response as Map);
  }

  // CREATE REAL MARKETPLACE LISTING
  Future<Map<String, dynamic>> createListing({
    required String title,
    required String description,
    required String category,
    required int pricePkr,
  }) async {
    final response = await api.post(
      '/api/marketplace/listings',
      {
        'title': title,
        'description': description,
        'category': category,
        'price_pkr': pricePkr,
      },
    );

    return Map<String, dynamic>.from(response as Map);
  }
}
