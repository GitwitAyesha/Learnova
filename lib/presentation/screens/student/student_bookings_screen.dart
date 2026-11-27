
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:learnova/core/theme/app_colors.dart';
import 'package:learnova/data/models/student_booking_model.dart';
import 'package:learnova/presentation/controllers/student_controller.dart';
import 'package:learnova/presentation/widgets/student_ui.dart';

import 'student_booking_details_screen.dart';

class StudentBookingsScreen extends StatefulWidget {
  const StudentBookingsScreen({super.key});

  @override
  State<StudentBookingsScreen> createState() =>
      _StudentBookingsScreenState();
}

class _StudentBookingsScreenState
    extends State<StudentBookingsScreen> {
  final StudentController controller =
  Get.isRegistered<StudentController>()
      ? Get.find<StudentController>()
      : Get.put(StudentController());

  final List<String> tabs = [
    'Upcoming',
    'Completed',
    'Cancelled',
  ];

  int selectedTab = 0;
  String? cancellingBookingId;

  @override
  void initState() {
    super.initState();

    // Fetch latest bookings whenever this screen opens.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        controller.loadBookings();
      }
    });
  }

  // REFRESH BOOKINGS FROM DATABASE
  Future<void> refreshBookings() async {
    await controller.loadBookings();
  }

  // OPEN BOOKING DETAILS
  Future<void> openBookingDetails(String bookingId) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => StudentBookingDetailsScreen(
          bookingId: bookingId,
        ),
      ),
    );

    // Reload after returning from details.
    if (mounted) {
      await refreshBookings();
    }
  }

  // REAL CANCEL BOOKING API
  Future<void> cancelBooking(
      StudentBookingModel booking,
      ) async {
    if (cancellingBookingId != null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.white,
          title: const Text('Cancel booking?'),
          content: Text(
            'Are you sure you want to cancel your '
                'session with ${booking.instructorName}?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Keep booking'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                'Cancel booking',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;

    setState(() {
      cancellingBookingId = booking.id;
    });

    try {
      // Calls PATCH /api/bookings/{id}/status
      await controller.cancel(booking.id);

      if (!mounted) return;

      StudentUi.message(
        context,
        'Booking cancelled successfully',
      );
    } catch (error) {
      if (!mounted) return;

      StudentUi.message(
        context,
        'Unable to cancel booking: $error',
      );
    } finally {
      if (mounted) {
        setState(() {
          cancellingBookingId = null;
        });
      }
    }
  }

  // RESCHEDULE API NOT AVAILABLE YET
  void showRescheduleInfo() {
    StudentUi.message(
      context,
      'Rescheduling will be available after '
          'the backend endpoint is implemented.',
    );
  }

  // STATUS COLOR
  Color statusBackground(String status) {
    switch (status) {
      case 'Confirmed':
        return AppColors.studentGreenLight;

      case 'Cancelled':
        return AppColors.studentYellowLight;

      case 'Completed':
        return AppColors.studentLavenderLight;

      default:
        return AppColors.studentYellowLight;
    }
  }

  // HEADER
  Widget buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 15),
      child: Row(
        children: [
          Expanded(
            child: StudentUi.title('My bookings'),
          ),

          InkWell(
            onTap: refreshBookings,
            child: const Padding(
              padding: EdgeInsets.all(8),
              child: Text(
                'Refresh',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // UPCOMING / COMPLETED / CANCELLED
  Widget buildTabs() {
    return Row(
      children: List.generate(tabs.length, (index) {
        final isSelected = selectedTab == index;

        return Expanded(
          child: InkWell(
            onTap: () {
              setState(() {
                selectedTab = index;
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(
                vertical: 15,
              ),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.border,
                    width: isSelected ? 2 : 1,
                  ),
                ),
              ),
              child: Text(
                tabs[index],
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: isSelected
                      ? FontWeight.w700
                      : FontWeight.w500,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  // BOOKING CARD
  Widget buildBookingCard(StudentBookingModel booking) {
    final isConfirmed = booking.status == 'Confirmed';
    final isPending = booking.status == 'Pending';
    final canCancel = isPending || isConfirmed;

    final isCancelling = cancellingBookingId == booking.id;

    return InkWell(
      onTap: () => openBookingDetails(booking.id),
      borderRadius: BorderRadius.circular(17),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: StudentUi.card(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // TEACHER + STATUS
            Row(
              children: [
                StudentUi.avatar(booking.initials),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.instructorName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.dark,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        '${booking.subject} · ${booking.duration}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                StudentUi.pill(
                  booking.status,
                  color: statusBackground(booking.status),
                ),
              ],
            ),

            const SizedBox(height: 15),

            // DATE / TIME / SESSION TYPE
            Wrap(
              spacing: 15,
              runSpacing: 9,
              children: [
                StudentUi.subtitle(booking.dateLabel),
                StudentUi.subtitle(booking.time),

                if (booking.type.isNotEmpty)
                  StudentUi.subtitle(booking.type),
              ],
            ),

            const SizedBox(height: 12),

            // BOOKING REFERENCE
            StudentUi.subtitle(
              'Booking ID: ${booking.id}',
            ),

            const SizedBox(height: 14),

            // ACTION BUTTONS
            if (canCancel)
              Row(
                children: [
                  StudentUi.button(
                    'View details',
                        () => openBookingDetails(booking.id),
                    filled: false,
                  ),

                  const SizedBox(width: 10),

                  StudentUi.button(
                    isCancelling ? 'Cancelling...' : 'Cancel',
                    isCancelling
                        ? () {}
                        : () => cancelBooking(booking),
                  ),
                ],
              )
            else
              Row(
                children: [
                  StudentUi.button(
                    'View details',
                        () => openBookingDetails(booking.id),
                    filled: false,
                  ),
                ],
              ),

            if (isConfirmed) ...[
              const SizedBox(height: 10),

              StudentUi.subtitle(
                'The teacher confirmed your request. '
                    'A meeting link is not available yet.',
              ),
            ],
          ],
        ),
      ),
    );
  }

  // LOADING STATE
  Widget buildLoadingState() {
    return const Center(
      child: CircularProgressIndicator(
        color: AppColors.primary,
      ),
    );
  }

  // EMPTY STATE
  Widget buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'No bookings found',
              style: TextStyle(
                color: AppColors.dark,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 9),

            StudentUi.subtitle(
              'You have no '
                  '${tabs[selectedTab].toLowerCase()} bookings.',
            ),

            const SizedBox(height: 16),

            TextButton(
              onPressed: refreshBookings,
              child: const Text(
                'Refresh bookings',
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ERROR STATE
  Widget buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Unable to load bookings',
              style: TextStyle(
                color: AppColors.dark,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),

            const SizedBox(height: 15),

            TextButton(
              onPressed: refreshBookings,
              child: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }

  // MAIN SCREEN
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      // Bottom navbar belongs to StudentMainScreen.
      body: SafeArea(
        child: Column(
          children: [
            buildHeader(),

            buildTabs(),

            Expanded(
              child: Obx(() {
                final isLoading =
                    controller.isBookingsLoading.value;

                final error =
                    controller.bookingError.value;

                final bookings =
                controller.bookingsByTab(selectedTab);

                if (isLoading && bookings.isEmpty) {
                  return buildLoadingState();
                }

                if (error.isNotEmpty && bookings.isEmpty) {
                  return buildErrorState(error);
                }

                if (bookings.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: refreshBookings,
                    child: ListView(
                      physics:
                      const AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(
                          height: MediaQuery.sizeOf(context).height *
                              0.45,
                          child: buildEmptyState(),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: refreshBookings,
                  child: ListView.separated(
                    physics:
                    const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(18),
                    itemCount: bookings.length,
                    separatorBuilder: (_, _) =>
                    const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      return buildBookingCard(
                        bookings[index],
                      );
                    },
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
