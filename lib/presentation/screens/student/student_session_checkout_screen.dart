
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:learnova/core/theme/app_colors.dart';
import 'package:learnova/presentation/controllers/student_controller.dart';
import 'package:learnova/presentation/widgets/student_ui.dart';

class StudentSessionCheckoutScreen extends StatefulWidget {
 final int teacherId;
 final String instructorName;
 final String subject;
 final String time;
 final String type;
 final String notes;
 final int hourlyRate;
 final DateTime date;

 const StudentSessionCheckoutScreen({
  super.key,
  required this.teacherId,
  required this.instructorName,
  required this.subject,
  required this.hourlyRate,
  required this.date,
  required this.time,
  required this.type,
  this.notes = '',
 });

 @override
 State<StudentSessionCheckoutScreen> createState() =>
     _StudentSessionCheckoutScreenState();
}

class _StudentSessionCheckoutScreenState
    extends State<StudentSessionCheckoutScreen> {
 final StudentController studentController =
 Get.isRegistered<StudentController>()
     ? Get.find<StudentController>()
     : Get.put(StudentController());

 int selectedDuration = 60;

 bool get hasRate => widget.hourlyRate > 0;

 int get estimatedCost {
  return (widget.hourlyRate * selectedDuration / 60).round();
 }

 String get formattedDate {
  return '${widget.date.day}/'
      '${widget.date.month}/'
      '${widget.date.year}';
 }

 Future<void> submitBooking() async {
  if (studentController.isCreatingBooking.value) return;

  if (!widget.date.isAfter(DateTime.now())) {
   StudentUi.message(
    context,
    'Selected session time has passed. '
        'Please choose another time.',
   );
   return;
  }

  // REAL FASTAPI BOOKING REQUEST
  final success = await studentController.createBooking(
   teacherId: widget.teacherId,
   scheduledAt: widget.date,
   durationMinutes: selectedDuration,
   note: widget.notes.isEmpty ? null : widget.notes,
  );

  if (!mounted) return;

  if (!success) {
   StudentUi.message(
    context,
    studentController.bookingError.value.isEmpty
        ? 'Unable to create booking'
        : studentController.bookingError.value,
   );
   return;
  }

  // Only show success after the server confirms creation.
  await showDialog<void>(
   context: context,
   barrierDismissible: false,
   builder: (dialogContext) {
    return AlertDialog(
     backgroundColor: AppColors.white,
     title: const Text('Booking request sent'),
     content: Text(
      'Your request for ${widget.instructorName} '
          'has been saved successfully.\n\n'
          'Date: $formattedDate\n'
          'Time: ${widget.time}\n'
          'Duration: $selectedDuration minutes\n\n'
          'The teacher can now review your request. '
          'No payment has been made.',
     ),
     actions: [
      TextButton(
       onPressed: () {
        Navigator.pop(dialogContext);
       },
       child: const Text('Done'),
      ),
     ],
    );
   },
  );

  if (!mounted) return;

  // Close checkout and booking selection screens.
  Navigator.pop(context);
  Navigator.pop(context);
 }

 Widget buildInstructorCard() {
  return Container(
   padding: const EdgeInsets.all(16),
   decoration: StudentUi.card(),
   child: Row(
    children: [
     StudentUi.avatar(
      widget.instructorName
          .trim()
          .split(RegExp(r'\s+'))
          .where((word) => word.isNotEmpty)
          .take(2)
          .map((word) => word[0].toUpperCase())
          .join(),
     ),

     const SizedBox(width: 12),

     Expanded(
      child: Column(
       crossAxisAlignment: CrossAxisAlignment.start,
       children: [
        Text(
         widget.instructorName,
         style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: AppColors.dark,
         ),
        ),

        const SizedBox(height: 5),

        StudentUi.subtitle(widget.subject),
       ],
      ),
     ),
    ],
   ),
  );
 }

 Widget buildDateTime() {
  return Container(
   padding: const EdgeInsets.all(16),
   decoration: StudentUi.card(),
   child: Column(
    children: [
     StudentUi.detail('Date', formattedDate),
     StudentUi.detail('Time', widget.time),
     StudentUi.detail('Session type', widget.type),
    ],
   ),
  );
 }

 Widget buildDuration() {
  return Row(
   children: [30, 60, 90].map((minutes) {
    final selected = selectedDuration == minutes;

    return Expanded(
     child: Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
       onTap: () {
        setState(() {
         selectedDuration = minutes;
        });
       },
       child: Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
         color: selected
             ? AppColors.primary
             : AppColors.white,
         border: Border.all(
          color: selected
              ? AppColors.primary
              : AppColors.border,
         ),
         borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
         '$minutes min',
         style: TextStyle(
          color: selected
              ? AppColors.white
              : AppColors.dark,
          fontSize: 12,
          fontWeight: FontWeight.w600,
         ),
        ),
       ),
      ),
     ),
    );
   }).toList(),
  );
 }

 Widget buildSummary() {
  return Container(
   padding: const EdgeInsets.all(17),
   decoration: StudentUi.card(),
   child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
     StudentUi.title('Booking summary'),

     const SizedBox(height: 12),

     StudentUi.detail(
      'Instructor',
      widget.instructorName,
     ),

     StudentUi.detail(
      'Duration',
      '$selectedDuration minutes',
     ),

     StudentUi.detail(
      'Session type',
      widget.type,
     ),

     StudentUi.detail(
      'Payment status',
      'Not paid',
     ),

     const Divider(color: AppColors.border),

     StudentUi.detail(
      'Estimated fee',
      hasRate
          ? 'PKR $estimatedCost'
          : 'Not available',
     ),

     const SizedBox(height: 10),

     StudentUi.subtitle(
      'This amount is only an estimate based on '
          'the instructor profile. The current booking '
          'API does not save fees or process payments.',
     ),
    ],
   ),
  );
 }

 Widget buildBottomBar() {
  return Container(
   padding: const EdgeInsets.all(16),
   color: AppColors.white,
   child: Row(
    children: [
     Expanded(
      child: Column(
       mainAxisSize: MainAxisSize.min,
       crossAxisAlignment: CrossAxisAlignment.start,
       children: [
        StudentUi.subtitle('Estimated fee'),

        const SizedBox(height: 5),

        Text(
         hasRate
             ? 'PKR $estimatedCost'
             : 'Not available',
         style: const TextStyle(
          color: AppColors.dark,
          fontWeight: FontWeight.bold,
          fontSize: 17,
         ),
        ),
       ],
      ),
     ),

     Obx(() {
      final loading =
          studentController.isCreatingBooking.value;

      return Expanded(
       child: InkWell(
        onTap: loading ? null : submitBooking,
        child: Container(
         height: 47,
         alignment: Alignment.center,
         decoration: BoxDecoration(
          color: loading
              ? AppColors.textSecondary
              : AppColors.primary,
          borderRadius: BorderRadius.circular(12),
         ),
         child: loading
             ? const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
           color: AppColors.white,
           strokeWidth: 2,
          ),
         )
             : const Text(
          'Send request',
          style: TextStyle(
           color: AppColors.white,
           fontWeight: FontWeight.bold,
           fontSize: 13,
          ),
         ),
        ),
       ),
      );
     }),
    ],
   ),
  );
 }

 @override
 Widget build(BuildContext context) {
  return Scaffold(
   backgroundColor: AppColors.background,

   appBar: AppBar(
    title: const Text('Confirm booking'),
    backgroundColor: AppColors.background,
   ),

   body: SafeArea(
    child: Column(
     children: [
      Expanded(
       child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
         buildInstructorCard(),

         const SizedBox(height: 24),

         StudentUi.title('1   Date and time'),

         const SizedBox(height: 12),

         buildDateTime(),

         const SizedBox(height: 24),

         StudentUi.title('2   Session details'),

         const SizedBox(height: 12),

         StudentUi.subtitle('Duration'),

         const SizedBox(height: 10),

         buildDuration(),

         if (widget.notes.isNotEmpty) ...[
          const SizedBox(height: 18),

          StudentUi.subtitle('Notes for instructor'),

          const SizedBox(height: 8),

          Text(widget.notes),
         ],

         const SizedBox(height: 24),

         StudentUi.title('3   Confirmation'),

         const SizedBox(height: 12),

         buildSummary(),

         const SizedBox(height: 20),

         StudentUi.subtitle(
          'The teacher will receive this request. '
              'Payment will be enabled after secure '
              'payment integration.',
         ),
        ],
       ),
      ),

      buildBottomBar(),
     ],
    ),
   ),
  );
 }
}
