
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:learnova/core/theme/app_colors.dart';
import 'package:learnova/presentation/controllers/teacher_booking_overview_controller.dart';

class TeacherScheduleScreen extends StatefulWidget {
  const TeacherScheduleScreen({super.key});

  @override
  State<TeacherScheduleScreen> createState() =>
      _TeacherScheduleScreenState();
}

class _TeacherScheduleScreenState
    extends State<TeacherScheduleScreen> {
  final TeacherBookingOverviewController controller =
  Get.isRegistered<TeacherBookingOverviewController>()
      ? Get.find<TeacherBookingOverviewController>()
      : Get.put(TeacherBookingOverviewController());

  DateTime selectedDate = DateTime.now();

  String selectedView = 'Month';

  final List<String> weekDays = [
    'Sun',
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
  ];

  Future<void> refreshSchedule() async {
    await controller.loadBookings();
  }

  void changeMonth(int difference) {
    setState(() {
      selectedDate = DateTime(
        selectedDate.year,
        selectedDate.month + difference,
        1,
      );
    });
  }

  void selectDate(DateTime date) {
    setState(() {
      selectedDate = date;
    });
  }

  String get monthTitle {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return '${months[selectedDate.month - 1]} '
        '${selectedDate.year}';
  }

  // DATE COMPARISON
  bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year &&
        a.month == b.month &&
        a.day == b.day;
  }

  // TRUE IF DATABASE HAS CONFIRMED SESSION
  bool hasSession(DateTime date) {
    return controller.sessionsForDate(date).isNotEmpty;
  }

  // SELECT VIEW
  Widget buildViewSelector() {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: AppColors.teacherBorder,
        ),
      ),
      child: Row(
        children: ['Day', 'Week', 'Month'].map((view) {
          final selected = selectedView == view;

          return Expanded(
            child: InkWell(
              onTap: () {
                setState(() {
                  selectedView = view;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                ),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.teacherPrimary
                      : AppColors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  view,
                  style: TextStyle(
                    color: selected
                        ? AppColors.white
                        : AppColors.teacherDark,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // CALENDAR HEADER
  Widget buildCalendarHeader() {
    return Row(
      children: [
        Expanded(
          child: Text(
            monthTitle,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppColors.teacherDark,
            ),
          ),
        ),

        TextButton(
          onPressed: () => changeMonth(-1),
          child: const Text('‹ Prev'),
        ),

        TextButton(
          onPressed: () => changeMonth(1),
          child: const Text('Next ›'),
        ),
      ],
    );
  }

  // CALENDAR DAY
  Widget buildCalendarDay(DateTime date) {
    final selected = isSameDay(date, selectedDate);
    final hasBooking = hasSession(date);

    return InkWell(
      onTap: () => selectDate(date),
      child: Container(
        margin: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.teacherPrimary
              : AppColors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${date.day}',
              style: TextStyle(
                color: selected
                    ? AppColors.white
                    : AppColors.teacherDark,
                fontSize: 12,
                fontWeight: selected
                    ? FontWeight.bold
                    : FontWeight.normal,
              ),
            ),

            if (hasBooking) ...[
              const SizedBox(height: 5),

              Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.white
                      : AppColors.teacherPrimary,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // MONTH CALENDAR
  Widget buildMonthCalendar() {
    final firstDay = DateTime(
      selectedDate.year,
      selectedDate.month,
      1,
    );

    final numberOfDays = DateTime(
      selectedDate.year,
      selectedDate.month + 1,
      0,
    ).day;

    final offset = firstDay.weekday % 7;

    final totalCells =
        ((offset + numberOfDays + 6) ~/ 7) * 7;

    return Column(
      children: [
        Row(
          children: weekDays.map((day) {
            return Expanded(
              child: Center(
                child: Text(
                  day,
                  style: const TextStyle(
                    color: AppColors.teacherMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            );
          }).toList(),
        ),

        const SizedBox(height: 12),

        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: totalCells,
          gridDelegate:
          const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
            childAspectRatio: 1,
          ),
          itemBuilder: (context, index) {
            final day = index - offset + 1;

            if (day < 1 || day > numberOfDays) {
              return const SizedBox.shrink();
            }

            final date = DateTime(
              selectedDate.year,
              selectedDate.month,
              day,
            );

            return buildCalendarDay(date);
          },
        ),
      ],
    );
  }

  // WEEK SELECTOR
  Widget buildWeekCalendar() {
    final start = selectedDate.subtract(
      Duration(days: selectedDate.weekday % 7),
    );

    return Row(
      children: List.generate(7, (index) {
        final date = start.add(Duration(days: index));

        return Expanded(
          child: Column(
            children: [
              Text(
                weekDays[index],
                style: const TextStyle(
                  color: AppColors.teacherMuted,
                  fontSize: 10,
                ),
              ),

              const SizedBox(height: 7),

              SizedBox(
                height: 50,
                child: buildCalendarDay(date),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget buildCalendar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: AppColors.teacherBorder,
        ),
      ),
      child: Column(
        children: [
          buildCalendarHeader(),

          const SizedBox(height: 16),

          if (selectedView == 'Month')
            buildMonthCalendar()
          else if (selectedView == 'Week')
            buildWeekCalendar()
          else
            TextButton(
              onPressed: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: selectedDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2100),
                );

                if (date != null) selectDate(date);
              },
              child: Text(
                'Selected: '
                    '${controller.formatDate(selectedDate)}',
              ),
            ),
        ],
      ),
    );
  }

  // ONE REAL SESSION
  Widget buildSessionCard(Map<String, dynamic> booking) {
    final date = controller.bookingDate(booking);

    if (date == null) {
      return const SizedBox.shrink();
    }

    final duration =
    (booking['duration_minutes'] as num).toInt();

    final endTime = date.add(
      Duration(minutes: duration),
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: AppColors.teacherBorder,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 75,
            padding: const EdgeInsets.symmetric(vertical: 10),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.teacherPurpleLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              controller.formatTime(date),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.teacherPrimary,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Booking #${booking['id']}',
                  style: const TextStyle(
                    color: AppColors.teacherDark,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  'Student #${booking['student_id']}',
                  style: const TextStyle(
                    color: AppColors.teacherMuted,
                    fontSize: 11,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  '${controller.formatTime(date)} – '
                      '${controller.formatTime(endTime)} '
                      '· $duration min',
                  style: const TextStyle(
                    color: AppColors.teacherMuted,
                    fontSize: 11,
                  ),
                ),

                if ((booking['note'] ?? '')
                    .toString()
                    .isNotEmpty) ...[
                  const SizedBox(height: 7),

                  Text(
                    booking['note'].toString(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.teacherDark,
                    ),
                  ),
                ],
              ],
            ),
          ),

          const Text(
            'Confirmed',
            style: TextStyle(
              color: AppColors.teacherGreen,
              fontWeight: FontWeight.bold,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  // SCHEDULED SESSIONS
  Widget buildSessions() {
    return Obx(() {
      final sessions =
      controller.sessionsForDate(selectedDate);

      if (controller.isLoading.value &&
          controller.bookings.isEmpty) {
        return const Center(
          child: CircularProgressIndicator(
            color: AppColors.teacherPrimary,
          ),
        );
      }

      if (controller.errorMessage.value.isNotEmpty &&
          controller.bookings.isEmpty) {
        return Column(
          children: [
            Text(controller.errorMessage.value),

            TextButton(
              onPressed: refreshSchedule,
              child: const Text('Retry'),
            ),
          ],
        );
      }

      if (sessions.isEmpty) {
        return Container(
          padding: const EdgeInsets.all(18),
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Text(
            'No confirmed sessions on this date.',
            style: TextStyle(
              color: AppColors.teacherMuted,
            ),
          ),
        );
      }

      return Column(
        children: sessions.map(buildSessionCard).toList(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.teacherBackground,

      // Navbar stays in TeacherMainScreen.
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: refreshSchedule,
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Schedule',
                      style: TextStyle(
                        color: AppColors.teacherDark,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  TextButton(
                    onPressed: refreshSchedule,
                    child: const Text('Refresh'),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              buildViewSelector(),

              const SizedBox(height: 18),

              // Obx rebuilds dots after loading bookings.
              Obx(() {
                controller.bookings.length;
                return buildCalendar();
              }),

              const SizedBox(height: 24),

              Text(
                'Sessions — '
                    '${controller.formatDate(selectedDate)}',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: AppColors.teacherDark,
                ),
              ),

              const SizedBox(height: 15),

              buildSessions(),

              const SizedBox(height: 15),

              const Text(
                'Only confirmed bookings are shown. '
                    'Availability and blocked time will be '
                    'enabled after the backend supports them.',
                style: TextStyle(
                  color: AppColors.teacherMuted,
                  fontSize: 11,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
