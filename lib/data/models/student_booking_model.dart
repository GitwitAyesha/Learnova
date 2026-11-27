
class StudentBookingModel {
  final String id;
  final String instructorName;
  final String subject;
  final String dateLabel;
  final String time;
  final String type;
  final String duration;
  final String topic;
  final String notes;
  final String paymentMethod;

  final int sessionFee;
  final int platformFee;

  final int? teacherId;
  final int? studentId;
  final DateTime? scheduledAt;

  String status;

  StudentBookingModel({
    required this.id,
    required this.instructorName,
    required this.subject,
    required this.dateLabel,
    required this.time,
    required this.type,
    required this.duration,
    required this.sessionFee,
    this.platformFee = 0,
    this.topic = '',
    this.notes = '',
    this.paymentMethod = 'Not paid',
    this.teacherId,
    this.studentId,
    this.scheduledAt,
    this.status = 'Pending',
  });

  // CONVERT FASTAPI RESPONSE INTO MODEL
  factory StudentBookingModel.fromApi(
      Map<String, dynamic> json, {
        String? instructorName,
        String? subject,
      }) {
    final dateTime = DateTime.parse(
      json['scheduled_at'].toString(),
    ).toLocal();

    final teacherId = (json['teacher_id'] as num).toInt();

    final durationMinutes =
    (json['duration_minutes'] as num).toInt();

    return StudentBookingModel(
      id: json['id'].toString(),
      teacherId: teacherId,
      studentId: (json['student_id'] as num).toInt(),
      scheduledAt: dateTime,

      instructorName:
      instructorName ?? 'Teacher #$teacherId',

      subject: subject ?? 'Session',

      dateLabel:
      '${dateTime.day}/${dateTime.month}/${dateTime.year}',

      time: formatTime(dateTime),

      duration: '$durationMinutes min',

      type: 'Online',

      topic: subject ?? '',

      notes: json['note']?.toString() ?? '',

      status: normalizeStatus(
        json['status']?.toString() ?? 'pending',
      ),

      // BookingOut currently has no payment fields.
      sessionFee: 0,
      platformFee: 0,
      paymentMethod: 'Not paid',
    );
  }

  // BACKEND STATUS -> UI STATUS
  static String normalizeStatus(String value) {
    switch (value.toLowerCase()) {
      case 'confirmed':
        return 'Confirmed';

      case 'completed':
        return 'Completed';

      case 'cancelled':
        return 'Cancelled';

      default:
        return 'Pending';
    }
  }

  // FORMAT TIME FOR UI
  static String formatTime(DateTime dateTime) {
    final hour = dateTime.hour % 12 == 0
        ? 12
        : dateTime.hour % 12;

    final minute =
    dateTime.minute.toString().padLeft(2, '0');

    final period =
    dateTime.hour >= 12 ? 'PM' : 'AM';

    return '$hour:$minute $period';
  }

  // PRICE
  int get total => sessionFee + platformFee;

  // AVATAR INITIALS
  String get initials {
    final parts = instructorName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();

    if (parts.isEmpty) return 'T';

    if (parts.length == 1) {
      return parts.first[0].toUpperCase();
    }

    return '${parts.first[0]}${parts.last[0]}'
        .toUpperCase();
  }

  // BOOKING TABS
  bool get isUpcoming {
    return status == 'Pending' ||
        status == 'Confirmed';
  }

  bool get isCompleted => status == 'Completed';

  bool get isCancelled => status == 'Cancelled';

  bool get isDemo => id.startsWith('DEMO-');
}
