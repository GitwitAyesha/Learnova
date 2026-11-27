
class TeacherSessionModel {
  final String id;
  final String title;
  final String subtitle;
  final DateTime date;
  final String startTime;
  final String endTime;
  final String status;

  const TeacherSessionModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.status,
  });
}
