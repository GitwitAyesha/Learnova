
class InstructorModel {
  final String id;
  final String name;
  final String subject;
  final String location;
  final String description;

  final int hourlyRate;
  final int reviewCount;
  final int students;
  final int sessions;
  final int experienceYears;

  final double rating;

  final List<String> skills;
  final List<String> languages;

  const InstructorModel({
    required this.id,
    required this.name,
    required this.subject,
    required this.hourlyRate,
    this.location = '',
    this.description = '',
    this.reviewCount = 0,
    this.students = 0,
    this.sessions = 0,
    this.experienceYears = 0,
    this.rating = 0,
    this.skills = const [],
    this.languages = const [],
  });

  // CONVERT BACKEND JSON INTO INSTRUCTOR MODEL
  factory InstructorModel.fromApi(
      Map<String, dynamic> json,
      ) {
    final String expertise =
        json['expertise']?.toString().trim() ?? '';

    return InstructorModel(
      id: json['id'].toString(),

      name: json['full_name']?.toString() ?? 'Instructor',

      subject: expertise.isEmpty
          ? 'Subject not provided'
          : expertise,

      description: json['bio']?.toString() ?? '',

      hourlyRate:
      int.tryParse(json['hourly_rate']?.toString() ?? '') ?? 0,

      // These fields aren't in the current instructor API.
      location: '',
      rating: 0,
      reviewCount: 0,
      students: 0,
      sessions: 0,
      experienceYears: 0,

      skills: expertise.isEmpty ? [] : [expertise],
      languages: const [],
    );
  }

  // GENERATE INITIALS FOR AVATAR
  String get initials {
    final parts = name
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

  // DATABASE TEACHER ID
  int? get teacherId {
    return int.tryParse(id);
  }

  bool get hasHourlyRate {
    return hourlyRate > 0;
  }
}
