
import 'package:flutter/material.dart';

import 'package:learnova/core/theme/app_colors.dart';
import 'package:learnova/presentation/widgets/student_ui.dart';

import 'student_session_checkout_screen.dart';

class BookingScreen extends StatefulWidget {
  final int? teacherId;
  final String instructorName;
  final String subject;
  final int hourlyRate;

  const BookingScreen({
    super.key,
    required this.instructorName,
    required this.subject,
    required this.hourlyRate,
    this.teacherId,
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  DateTime selectedDate = DateTime.now();

  String? selectedTime;
  String selectedType = 'Online';

  final TextEditingController notesController =
  TextEditingController();

  final List<String> timeSlots = [
    '9:00 AM',
    '10:00 AM',
    '11:00 AM',
    '12:00 PM',
    '2:00 PM',
    '3:00 PM',
    '4:00 PM',
    '5:00 PM',
    '6:00 PM',
    '7:00 PM',
    '8:00 PM',
  ];

  @override
  void dispose() {
    notesController.dispose();
    super.dispose();
  }

  // FORMAT SELECTED DATE
  String get formattedDate {
    return '${selectedDate.day}/'
        '${selectedDate.month}/'
        '${selectedDate.year}';
  }

  // CONVERT SELECTED TIME INTO DATETIME
  DateTime buildScheduledAt(String time) {
    final parts = time.split(' ');
    final clock = parts[0].split(':');

    int hour = int.parse(clock[0]);
    final int minute = int.parse(clock[1]);

    final period = parts[1];

    if (period == 'PM' && hour != 12) {
      hour += 12;
    }

    if (period == 'AM' && hour == 12) {
      hour = 0;
    }

    return DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      hour,
      minute,
    );
  }

  // SELECT DATE
  Future<void> selectDate() async {
    final today = DateTime.now();

    final selected = await showDatePicker(
      context: context,
      initialDate: DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
      ),
      firstDate: DateTime(
        today.year,
        today.month,
        today.day,
      ),
      lastDate: today.add(
        const Duration(days: 365),
      ),
    );

    if (selected == null) return;

    setState(() {
      selectedDate = selected;
      selectedTime = null;
    });
  }

  // OPEN CHECKOUT SCREEN WITH REAL TEACHER ID
  Future<void> continueToCheckout() async {
    final teacherId = widget.teacherId;

    // VALIDATE TEACHER ID
    if (teacherId == null || teacherId <= 0) {
      StudentUi.message(
        context,
        'Teacher ID missing. Please select an instructor from Explore.',
      );
      return;
    }

    // VALIDATE TIME
    if (selectedTime == null) {
      StudentUi.message(
        context,
        'Please select a session time.',
      );
      return;
    }

    // CREATE DATETIME
    final scheduledAt = buildScheduledAt(
      selectedTime!,
    );

    // VALIDATE FUTURE DATE
    if (!scheduledAt.isAfter(DateTime.now())) {
      StudentUi.message(
        context,
        'Please select a future date and time.',
      );
      return;
    }

    // NAVIGATE TO CHECKOUT
    final bookingCreated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            StudentSessionCheckoutScreen(
              teacherId: teacherId,
              instructorName: widget.instructorName,
              subject: widget.subject,
              hourlyRate: widget.hourlyRate,
              date: scheduledAt,
              time: selectedTime!,
              type: selectedType,
              notes: notesController.text.trim(),
            ),
      ),
    );

    if (!mounted) return;

    // RETURN TO INSTRUCTOR DETAILS AFTER SUCCESS
    if (bookingCreated == true) {
      Navigator.pop(context);
    }
  }

  // INSTRUCTOR CARD
  Widget buildInstructorCard() {
    final initials = widget.instructorName
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .take(2)
        .map((word) => word[0].toUpperCase())
        .join();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: StudentUi.card(),
      child: Row(
        children: [
          StudentUi.avatar(
            initials.isEmpty ? 'T' : initials,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.instructorName,
                  style: const TextStyle(
                    color: AppColors.dark,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                StudentUi.subtitle(
                  widget.subject,
                ),
              ],
            ),
          ),

          Text(
            widget.hourlyRate > 0
                ? 'PKR ${widget.hourlyRate}/hr'
                : 'Rate not set',
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // DATE SELECTION
  Widget buildDateSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StudentUi.title('Select date'),

        const SizedBox(height: 12),

        InkWell(
          onTap: selectDate,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: StudentUi.card(),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    formattedDate,
                    style: const TextStyle(
                      color: AppColors.dark,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                const Text(
                  'Change',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // TIME SLOTS
  Widget buildTimeSlots() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StudentUi.title('Select time'),

        const SizedBox(height: 12),

        Wrap(
          spacing: 9,
          runSpacing: 10,
          children: timeSlots.map((time) {
            final isSelected = selectedTime == time;

            return InkWell(
              onTap: () {
                setState(() {
                  selectedTime = time;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.white,
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.border,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  time,
                  style: TextStyle(
                    color: isSelected
                        ? AppColors.white
                        : AppColors.dark,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            );
          }).toList(),
        ),

        const SizedBox(height: 10),

        StudentUi.subtitle(
          'These are suggested times. Teacher availability '
              'is not verified yet.',
        ),
      ],
    );
  }

  // SESSION TYPE
  Widget buildSessionType() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StudentUi.title('Session type'),

        const SizedBox(height: 12),

        Row(
          children: [
            buildTypeButton('Online'),

            const SizedBox(width: 10),

            buildTypeButton('In-person'),
          ],
        ),
      ],
    );
  }

  // REUSABLE TYPE BUTTON
  Widget buildTypeButton(String type) {
    final isSelected = selectedType == type;

    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            selectedType = type;
          });
        },
        child: Container(
          height: 45,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary
                : AppColors.white,
            border: Border.all(
              color: isSelected
                  ? AppColors.primary
                  : AppColors.border,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            type,
            style: TextStyle(
              color: isSelected
                  ? AppColors.white
                  : AppColors.dark,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  // NOTES FIELD
  Widget buildNotes() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StudentUi.title('Notes for instructor'),

        const SizedBox(height: 12),

        TextField(
          controller: notesController,
          maxLines: 4,
          maxLength: 1000,
          decoration: InputDecoration(
            hintText: 'What would you like to learn?',
            filled: true,
            fillColor: AppColors.white,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: AppColors.border,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: AppColors.primary,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // CONTINUE BUTTON
  Widget buildBottomButton() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: AppColors.white,
      child: Row(
        children: [
          StudentUi.button(
            'Continue',
            continueToCheckout,
          ),
        ],
      ),
    );
  }

  // MAIN SCREEN
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text('Book session'),
        backgroundColor: AppColors.background,
      ),

      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(18),
                children: [
                  // INSTRUCTOR DETAILS
                  buildInstructorCard(),

                  const SizedBox(height: 24),

                  // DATE
                  buildDateSelector(),

                  const SizedBox(height: 24),

                  // TIME
                  buildTimeSlots(),

                  const SizedBox(height: 24),

                  // SESSION TYPE
                  buildSessionType(),

                  const SizedBox(height: 24),

                  // NOTES
                  buildNotes(),

                  const SizedBox(height: 20),
                ],
              ),
            ),

            // CHECKOUT BUTTON
            buildBottomButton(),
          ],
        ),
      ),
    );
  }
}
