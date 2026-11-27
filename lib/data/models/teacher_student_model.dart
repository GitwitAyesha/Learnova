
class TeacherStudentModel {
  final String name;
  final String initials;
  final String subject;
  final int sessions;
  final String lastSession;
  final bool isActive;

  const TeacherStudentModel({
    required this.name,
    required this.initials,
    required this.subject,
    required this.sessions,
    required this.lastSession,
    this.isActive = true,
  });
}
