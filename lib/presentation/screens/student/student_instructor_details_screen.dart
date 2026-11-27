
import 'package:flutter/material.dart';

import 'package:learnova/core/theme/app_colors.dart';
import 'package:learnova/data/models/instructor_model.dart';
import 'package:learnova/presentation/widgets/student_ui.dart';

import 'booking_screen.dart';

class StudentInstructorDetailsScreen extends StatefulWidget {
 final InstructorModel instructor;

 const StudentInstructorDetailsScreen({
  super.key,
  required this.instructor,
 });

 @override
 State<StudentInstructorDetailsScreen> createState() =>
     _StudentInstructorDetailsScreenState();
}

class _StudentInstructorDetailsScreenState
    extends State<StudentInstructorDetailsScreen> {
 int selectedTab = 0;

 InstructorModel get instructor => widget.instructor;

 void openBooking() {
  Navigator.push(
   context,
   MaterialPageRoute(
    builder: (context) => BookingScreen(
     teacherId: instructor.teacherId,
     instructorName: instructor.name,
     subject: instructor.subject,
     hourlyRate: instructor.hourlyRate,
    ),
   ),
  );
 }

 Widget buildTab(String title, int index) {
  final selected = selectedTab == index;

  return Expanded(
   child: InkWell(
    onTap: () {
     setState(() {
      selectedTab = index;
     });
    },
    child: Container(
     padding: const EdgeInsets.all(14),
     decoration: BoxDecoration(
      border: Border(
       bottom: BorderSide(
        color: selected
            ? AppColors.primary
            : AppColors.border,
        width: selected ? 2 : 1,
       ),
      ),
     ),
     child: Text(
      title,
      textAlign: TextAlign.center,
      style: TextStyle(
       fontSize: 12,
       color: selected
           ? AppColors.primary
           : AppColors.textSecondary,
      ),
     ),
    ),
   ),
  );
 }

 Widget buildAbout() {
  return Column(
   crossAxisAlignment: CrossAxisAlignment.start,
   children: [
    StudentUi.subtitle(
     instructor.description.isEmpty
         ? 'Instructor information will be loaded '
         'from the teacher profile API.'
         : instructor.description,
    ),

    const SizedBox(height: 22),

    StudentUi.title('Subjects'),

    const SizedBox(height: 12),

    Wrap(
     spacing: 8,
     runSpacing: 8,
     children: instructor.skills.map((skill) {
      return StudentUi.pill(
       skill,
       color: AppColors.studentLavenderLight,
      );
     }).toList(),
    ),

    const SizedBox(height: 20),

    StudentUi.title('Languages'),

    const SizedBox(height: 12),

    Wrap(
     spacing: 8,
     children: instructor.languages.map((language) {
      return StudentUi.pill(language);
     }).toList(),
    ),
   ],
  );
 }

 Widget buildReviews() {
  return Container(
   padding: const EdgeInsets.all(16),
   decoration: StudentUi.card(),
   child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
     StudentUi.title(
      '${instructor.rating} rating',
     ),

     const SizedBox(height: 8),

     StudentUi.subtitle(
      '${instructor.reviewCount} reviews',
     ),

     const SizedBox(height: 12),

     StudentUi.subtitle(
      'Individual reviews will be loaded '
          'from the Reviews API.',
     ),
    ],
   ),
  );
 }

 Widget buildAvailability() {
  return Container(
   padding: const EdgeInsets.all(16),
   decoration: StudentUi.card(),
   child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
     StudentUi.title('Availability'),

     const SizedBox(height: 10),

     StudentUi.subtitle(
      'Available booking dates and times will '
          'come from the teacher schedule API.',
     ),

     const SizedBox(height: 15),

     Row(
      children: [
       StudentUi.button(
        'Book session',
        openBooking,
       ),
      ],
     ),
    ],
   ),
  );
 }

 @override
 Widget build(BuildContext context) {
  return Scaffold(
   backgroundColor: AppColors.background,

   appBar: AppBar(
    backgroundColor: AppColors.background,
    title: const Text('Instructor profile'),
   ),

   body: SafeArea(
    child: Column(
     children: [
      Expanded(
       child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
         Center(
          child: StudentUi.avatar(
           instructor.initials,
           radius: 38,
          ),
         ),

         const SizedBox(height: 13),

         Center(
          child: StudentUi.title(instructor.name),
         ),

         const SizedBox(height: 6),

         Center(
          child: StudentUi.subtitle(
           instructor.subject,
          ),
         ),

         const SizedBox(height: 9),

         Center(
          child: StudentUi.subtitle(
           '${instructor.rating} (${instructor.reviewCount} reviews)'
               ' · ${instructor.location}',
          ),
         ),

         const SizedBox(height: 20),

         Container(
          padding: const EdgeInsets.all(15),
          decoration: StudentUi.card(),
          child: Row(
           children: [
            Expanded(
             child: Column(
              children: [
               StudentUi.title(
                '${instructor.students}',
               ),
               StudentUi.subtitle('Students'),
              ],
             ),
            ),
            Expanded(
             child: Column(
              children: [
               StudentUi.title(
                '${instructor.sessions}',
               ),
               StudentUi.subtitle('Sessions'),
              ],
             ),
            ),
            Expanded(
             child: Column(
              children: [
               StudentUi.title(
                '${instructor.experienceYears} yrs',
               ),
               StudentUi.subtitle('Experience'),
              ],
             ),
            ),
           ],
          ),
         ),

         const SizedBox(height: 22),

         Row(
          children: [
           buildTab('About', 0),
           buildTab('Reviews', 1),
           buildTab('Availability', 2),
          ],
         ),

         const SizedBox(height: 20),

         if (selectedTab == 0) buildAbout(),
         if (selectedTab == 1) buildReviews(),
         if (selectedTab == 2) buildAvailability(),
        ],
       ),
      ),

      Container(
       padding: const EdgeInsets.all(16),
       color: AppColors.white,
       child: Row(
        children: [
         Expanded(
          child: Column(
           crossAxisAlignment:
           CrossAxisAlignment.start,
           children: [
            StudentUi.subtitle('Per session'),
            StudentUi.title(
             'PKR ${instructor.hourlyRate}',
            ),
           ],
          ),
         ),

         StudentUi.button(
          'Book session',
          openBooking,
         ),
        ],
       ),
      ),
     ],
    ),
   ),
  );
 }
}
