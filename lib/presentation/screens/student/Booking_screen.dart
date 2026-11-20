
import 'package:flutter/material.dart';
import 'package:learnova/core/theme/app_colors.dart';

class BookingScreen extends StatefulWidget {
  final String instructorName;
  final String subject;
  final int hourlyRate;

  const BookingScreen({
    super.key,
    required this.instructorName,
    required this.subject,
    required this.hourlyRate,
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  int selectedDate = 0;
  int selectedTime = -1;
  int selectedType = 0;

  final List<String> timeSlots = [
    '09:00 AM',
    '10:00 AM',
    '11:00 AM',
    '02:00 PM',
    '04:00 PM',
    '06:00 PM',
  ];

  final List<String> sessionTypes = [
    'Online',
    'In Person',
  ];

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.dark,
        title: const Text('Book a Session'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // INSTRUCTOR DETAILS
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.account_circle,
                              size: 60,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.instructorName,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(widget.subject),
                                  const SizedBox(height: 5),
                                  Text(
                                    'PKR ${widget.hourlyRate} / session',
                                    style: const TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 25),

                      const Text(
                        'Select Date',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 12),

                      SizedBox(
                        height: 85,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: 7,
                          itemBuilder: (context, index) {
                            final date =
                            today.add(Duration(days: index));
                            final isSelected = selectedDate == index;

                            final dayNames = [
                              'Mon',
                              'Tue',
                              'Wed',
                              'Thu',
                              'Fri',
                              'Sat',
                              'Sun',
                            ];

                            return InkWell(
                              onTap: () {
                                setState(() {
                                  selectedDate = index;
                                  selectedTime = -1;
                                });
                              },
                              child: Container(
                                width: 65,
                                margin: const EdgeInsets.only(right: 10),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.white,
                                  borderRadius:
                                  BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppColors.border,
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment:
                                  MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      dayNames[date.weekday - 1],
                                      style: TextStyle(
                                        color: isSelected
                                            ? AppColors.white
                                            : AppColors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 7),
                                    Text(
                                      '${date.day}',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: isSelected
                                            ? AppColors.white
                                            : AppColors.dark,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 25),

                      const Text(
                        'Select Time',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 12),

                      GridView.builder(
                        shrinkWrap: true,
                        physics:
                        const NeverScrollableScrollPhysics(),
                        gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 2.5,
                        ),
                        itemCount: timeSlots.length,
                        itemBuilder: (context, index) {
                          final isSelected = selectedTime == index;

                          return InkWell(
                            onTap: () {
                              setState(() {
                                selectedTime = index;
                              });
                            },
                            child: Container(
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.white,
                                borderRadius:
                                BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.border,
                                ),
                              ),
                              child: Text(
                                timeSlots[index],
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isSelected
                                      ? AppColors.white
                                      : AppColors.dark,
                                ),
                              ),
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 25),

                      const Text(
                        'Session Type',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Row(
                        children: List.generate(
                          sessionTypes.length,
                              (index) {
                            final isSelected = selectedType == index;

                            return Expanded(
                              child: InkWell(
                                onTap: () {
                                  setState(() {
                                    selectedType = index;
                                  });
                                },
                                child: Container(
                                  margin: EdgeInsets.only(
                                    right: index == 0 ? 10 : 0,
                                  ),
                                  padding: const EdgeInsets.all(15),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppColors.white,
                                    borderRadius:
                                    BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    sessionTypes[index],
                                    style: TextStyle(
                                      color: isSelected
                                          ? AppColors.white
                                          : AppColors.dark,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // BOTTOM BOOKING BUTTON
            Container(
              padding: const EdgeInsets.all(20),
              color: AppColors.white,
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total (1 Session)'),
                      Text(
                        'PKR ${widget.hourlyRate}',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 19,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 15),

                  InkWell(
                    onTap: () {
                      if (selectedTime == -1) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Please select a time slot',
                            ),
                          ),
                        );
                        return;
                      }

                      final date = today.add(
                        Duration(days: selectedDate),
                      );

                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        builder: (sheetContext) {
                          return SafeArea(
                            child: SingleChildScrollView(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.event_available,
                                      color: AppColors.primary,
                                      size: 55,
                                    ),

                                    const SizedBox(height: 12),

                                    const Text(
                                      'Booking Preview',
                                      style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),

                                    const SizedBox(height: 16),

                                    Text(widget.instructorName),
                                    Text(widget.subject),

                                    const SizedBox(height: 8),

                                    Text(
                                      '${date.day}/${date.month}/${date.year}',
                                    ),

                                    Text(timeSlots[selectedTime]),
                                    Text(sessionTypes[selectedType]),

                                    const SizedBox(height: 10),

                                    Text(
                                      'Total: PKR ${widget.hourlyRate}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),

                                    const SizedBox(height: 12),

                                    const Text(
                                      'This is a preview only. No booking or payment has been made.',
                                      textAlign: TextAlign.center,
                                    ),

                                    const SizedBox(height: 20),

                                    InkWell(
                                      onTap: () {
                                        Navigator.pop(sheetContext);
                                      },
                                      child: Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(15),
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: AppColors.primary,
                                          borderRadius:
                                          BorderRadius.circular(12),
                                        ),
                                        child: const Text(
                                          'Done',
                                          style: TextStyle(
                                            color: AppColors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Text(
                        'Continue Booking',
                        style: TextStyle(
                          color: AppColors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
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
