
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:learnova/core/theme/app_colors.dart';
import 'package:learnova/data/models/student_booking_model.dart';
import 'package:learnova/presentation/controllers/student_controller.dart';
import 'package:learnova/presentation/widgets/student_ui.dart';

class StudentBookingDetailsScreen extends StatelessWidget {
  final String bookingId;

  const StudentBookingDetailsScreen({
    super.key,
    required this.bookingId,
  });

  Future<void> cancelBooking(
      BuildContext context,
      StudentController controller,
      ) async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: AppColors.white,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StudentUi.title('Cancel booking'),

                const SizedBox(height: 10),

                StudentUi.subtitle(
                  'This is a demo cancellation. '
                      'No refund will be processed.',
                ),

                const SizedBox(height: 18),

                Row(
                  children: [
                    StudentUi.button(
                      'Keep booking',
                          () => Navigator.pop(sheetContext, false),
                      filled: false,
                    ),

                    const SizedBox(width: 10),

                    StudentUi.button(
                      'Cancel booking',
                          () => Navigator.pop(sheetContext, true),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (confirmed == true) {
      controller.cancel(bookingId);

      if (context.mounted) {
        StudentUi.message(
          context,
          'Booking cancelled locally (demo)',
        );
      }
    }
  }

  Widget buildCard(
      String heading,
      List<Widget> children,
      ) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: StudentUi.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StudentUi.title(heading),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget buildDetails(
      BuildContext context,
      StudentBookingModel booking,
      StudentController controller,
      ) {
    return SafeArea(
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: StudentUi.card(),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          StudentUi.pill(booking.status),
                          const Spacer(),
                          StudentUi.subtitle(
                            'Booking ${booking.id}',
                          ),
                        ],
                      ),

                      const SizedBox(height: 15),

                      Row(
                        children: [
                          StudentUi.avatar(booking.initials),

                          const SizedBox(width: 12),

                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Text(
                                  booking.instructorName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                StudentUi.subtitle(
                                  booking.subject,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 15),

                Container(
                  padding: const EdgeInsets.all(17),
                  decoration: BoxDecoration(
                    color: AppColors.studentLavenderLight,
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      StudentUi.title(
                        booking.type == 'Online'
                            ? 'Video session'
                            : 'In-person session',
                      ),

                      const SizedBox(height: 8),

                      StudentUi.subtitle(
                        'Joining details will be available '
                            'after confirmation.',
                      ),

                      const SizedBox(height: 14),

                      Row(
                        children: [
                          StudentUi.button(
                            'Join session',
                                () => StudentUi.message(
                              context,
                              'No verified meeting link yet',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 15),

                buildCard(
                  'Session',
                  [
                    StudentUi.detail('Date', booking.dateLabel),
                    StudentUi.detail('Time', booking.time),
                    StudentUi.detail('Duration', booking.duration),
                    StudentUi.detail('Type', booking.type),
                    StudentUi.detail(
                      'Topic',
                      booking.topic.isEmpty
                          ? booking.subject
                          : booking.topic,
                    ),
                  ],
                ),

                const SizedBox(height: 15),

                buildCard(
                  'Payment',
                  [
                    StudentUi.detail(
                      'Session fee',
                      'PKR ${booking.sessionFee}',
                    ),
                    StudentUi.detail(
                      'Platform fee',
                      'PKR ${booking.platformFee}',
                    ),
                    StudentUi.detail(
                      'Total',
                      'PKR ${booking.total}',
                    ),
                    StudentUi.detail(
                      'Method',
                      booking.paymentMethod,
                    ),
                    StudentUi.detail(
                      'Status',
                      booking.paymentMethod == 'Not paid'
                          ? 'Unpaid'
                          : 'Demo only',
                    ),
                  ],
                ),

                const SizedBox(height: 15),

                buildCard(
                  'Notes for instructor',
                  [
                    StudentUi.subtitle(
                      booking.notes.isEmpty
                          ? 'No notes added'
                          : booking.notes,
                    ),
                  ],
                ),
              ],
            ),
          ),

          Container(
            color: AppColors.white,
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    StudentUi.button(
                      'Message teacher',
                          () => StudentUi.message(
                        context,
                        'Messaging API is not connected yet',
                      ),
                    ),
                  ],
                ),

                if (booking.isUpcoming) ...[
                  const SizedBox(height: 10),

                  Row(
                    children: [
                      StudentUi.button(
                        'Reschedule',
                            () => StudentUi.message(
                          context,
                          'Reschedule from the My Bookings tab',
                        ),
                        filled: false,
                      ),

                      const SizedBox(width: 10),

                      StudentUi.button(
                        'Cancel booking',
                            () => cancelBooking(context, controller),
                        filled: false,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<StudentController>();

    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text('Booking details'),
        backgroundColor: AppColors.background,
      ),

      body: Obx(() {
        final matches = controller.bookings
            .where((booking) => booking.id == bookingId)
            .toList();

        if (matches.isEmpty) {
          return const Center(
            child: Text('Booking not found'),
          );
        }

        return buildDetails(
          context,
          matches.first,
          controller,
        );
      }),
    );
  }
}
