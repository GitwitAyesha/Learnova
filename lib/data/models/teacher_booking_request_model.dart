
import 'package:flutter/material.dart';

class TeacherBookingRequest {
  final String id;
  final String name;
  final String initials;
  final String subject;
  final String date;
  final String fullDate;
  final String time;
  final String endTime;
  final String duration;
  final String sessionType;
  final String notes;
  final int price;
  final Color avatarBackground;
  final Color avatarText;
  final String education;
  final List<String> skills;

  String status;

  TeacherBookingRequest({
    required this.id,
    required this.name,
    required this.initials,
    required this.subject,
    required this.date,
    required this.fullDate,
    required this.time,
    required this.endTime,
    required this.duration,
    required this.sessionType,
    required this.notes,
    required this.price,
    required this.avatarBackground,
    required this.avatarText,
    required this.education,
    required this.skills,
    this.status = 'Pending',
  });

  int get platformFee => (price * 0.10).round();

  int get teacherEarnings => price - platformFee;
}
