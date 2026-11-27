
import 'package:learnova/core/services/learnova_api_client.dart';

class StudentRepositoryImpl {
  final LearnovaApiClient api = LearnovaApiClient();

  // GET AVAILABLE TEACHERS
  Future<List<Map<String, dynamic>>> getInstructors({
    String query = '',
  }) async {
    final response = await api.get(
      '/api/users/instructors',
      query: query.isEmpty ? null : {'q': query},
      authenticated: false,
    );

    return (response as List)
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
  }

  // GET ONE INSTRUCTOR
  Future<Map<String, dynamic>> getInstructorDetails(
      int teacherId,
      ) async {
    final response = await api.get(
      '/api/users/instructors/$teacherId',
      authenticated: false,
    );

    return Map<String, dynamic>.from(response as Map);
  }

  // CREATE REAL BOOKING REQUEST
  Future<Map<String, dynamic>> createBooking({
    required int teacherId,
    required DateTime scheduledAt,
    required int durationMinutes,
    String? note,
  }) async {
    final response = await api.post(
      '/api/bookings',
      {
        'teacher_id': teacherId,
        'scheduled_at': scheduledAt.toUtc().toIso8601String(),
        'duration_minutes': durationMinutes,
        'note': note,
      },
    );

    return Map<String, dynamic>.from(response as Map);
  }

  // REAL BOOKING HISTORY
  Future<List<Map<String, dynamic>>> getBookings() async {
    final response = await api.get('/api/bookings');

    return (response as List)
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
  }

  // CANCEL BOOKING
  Future<Map<String, dynamic>> cancelBooking(
      int bookingId,
      ) async {
    final response = await api.patch(
      '/api/bookings/$bookingId/status',
      {},
      query: {'status': 'cancelled'},
    );

    return Map<String, dynamic>.from(response as Map);
  }

  // GET MARKETPLACE LISTINGS
  Future<List<Map<String, dynamic>>> getResources({
    String query = '',
  }) async {
    final response = await api.get(
      '/api/marketplace/listings',
      query: query.isEmpty ? null : {'q': query},
      authenticated: false,
    );

    return (response as List)
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
  }

  // CREATE UNPAID ORDER - NOT A PAYMENT
  Future<Map<String, dynamic>> createOrder(
      int listingId,
      ) async {
    final response = await api.post(
      '/api/marketplace/orders/$listingId',
      {},
    );

    return Map<String, dynamic>.from(response as Map);
  }

  // MY ORDERS
  Future<List<Map<String, dynamic>>> getOrders() async {
    final response = await api.get(
      '/api/marketplace/orders',
    );

    return (response as List)
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
  }

  // AI ASSISTANT
  Future<String> sendAiMessage(String message) async {
    final response = await api.post(
      '/api/ai/chat',
      {'message': message},
    );

    return (response as Map)['reply'].toString();
  }

  // UPDATE MY PROFILE
  Future<Map<String, dynamic>> updateProfile({
    String? fullName,
    String? phone,
    String? bio,
  }) async {
    final body = <String, dynamic>{};

    if (fullName != null) body['full_name'] = fullName;
    if (phone != null) body['phone'] = phone;
    if (bio != null) body['bio'] = bio;

    final response = await api.patch(
      '/api/users/me',
      body,
    );

    return Map<String, dynamic>.from(response as Map);
  }
}
