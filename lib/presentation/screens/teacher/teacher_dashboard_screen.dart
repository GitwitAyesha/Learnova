import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import 'package:learnova/core/constants/app_assets.dart';
import 'package:learnova/core/theme/app_colors.dart';
import 'package:learnova/presentation/controllers/auth_controller.dart';
import 'package:learnova/presentation/controllers/teacher_booking_overview_controller.dart';

class TeacherDashboardScreen extends StatefulWidget {
  final VoidCallback onRequestsTap;
  final VoidCallback onScheduleTap;
  final VoidCallback onProfileTap;
  final VoidCallback onInsightsTap;
  final VoidCallback onReviewsTap;

  const TeacherDashboardScreen({
    super.key,
    required this.onRequestsTap,
    required this.onScheduleTap,
    required this.onProfileTap,
    required this.onInsightsTap,
    required this.onReviewsTap,
  });

  @override
  State<TeacherDashboardScreen> createState() =>
      _TeacherDashboardScreenState();
}

class _TeacherDashboardScreenState
    extends State<TeacherDashboardScreen> {
  final AuthController authController =
  Get.isRegistered<AuthController>()
      ? Get.find<AuthController>()
      : Get.put(AuthController());

  final TeacherBookingOverviewController bookingController =
  Get.isRegistered<TeacherBookingOverviewController>()
      ? Get.find<TeacherBookingOverviewController>()
      : Get.put(TeacherBookingOverviewController());

  // Booking status comes from PostgreSQL via GET /api/bookings.
  Future<void> refreshDashboard() async {
    await bookingController.loadBookings();
  }


  bool isUpdatingBooking = false;

  // Use the same booking API as the Teacher Requests screen.
  Future<void> decideBooking(String bookingId, {required bool accept}) async {
    if (isUpdatingBooking) return;
    final id = int.tryParse(bookingId);
    if (id == null) {
      showInfo('Invalid booking ID');
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(accept ? 'Accept request?' : 'Decline request?'),
        content: Text(
          accept
              ? 'Confirm booking #$bookingId?'
              : 'Cancel booking #$bookingId? The backend stores this as cancelled.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Back'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    setState(() => isUpdatingBooking = true);
    try {
      if (accept) {
        await bookingController.repository.acceptBooking(id);
      } else {
        await bookingController.repository.cancelBooking(id);
      }
      await bookingController.loadBookings();
      if (!mounted) return;
      showInfo(accept ? 'Booking confirmed' : 'Booking cancelled');
    } catch (error) {
      if (!mounted) return;
      showInfo('Could not update booking: $error');
    } finally {
      if (mounted) setState(() => isUpdatingBooking = false);
    }
  }

  DateTime? bookingDate(Map<String, dynamic> booking) =>
      bookingController.bookingDate(booking);

  String bookingStudent(Map<String, dynamic> booking) =>
      'Student #${booking['student_id']}';

  int get sessionsThisWeek {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: now.weekday - 1));
    final end = start.add(const Duration(days: 7));
    return bookingController.bookings.where((booking) {
      final date = bookingDate(booking);
      final status = booking['status']?.toString().toLowerCase();
      return date != null &&
          !date.isBefore(start) && date.isBefore(end) &&
          (status == 'confirmed' || status == 'completed');
    }).length;
  }

  int get uniqueStudents {
    return bookingController.bookings
        .map((booking) => booking['student_id'])
        .where((id) => id != null)
        .toSet()
        .length;
  }

  List<Map<String, dynamic>> get pendingRequests {
    final items = bookingController.bookings
        .where((b) => b['status']?.toString().toLowerCase() == 'pending')
        .toList();
    items.sort((a, b) {
      final da = bookingDate(a);
      final db = bookingDate(b);
      if (da == null) return 1;
      if (db == null) return -1;
      return da.compareTo(db);
    });
    return items;
  }

  String describeDate(DateTime? date) {
    if (date == null) return 'Date unavailable';
    return '${date.day}/${date.month}/${date.year}';
  }

  String get teacherName {
    final value = authController.userProfile['full_name'];
    final name = value?.toString().trim() ?? '';

    return name.isEmpty ? 'Teacher' : name;
  }

  String get teacherInitials {
    final name = teacherName;

    if (name == 'Teacher') return 'T';

    final parts = name.split(RegExp(r'\s+'));

    if (parts.length == 1) {
      return parts.first[0].toUpperCase();
    }

    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  void showInfo(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  Widget figmaIcon(
      String path, {
        double size = 22,
      }) {
    return Image.asset(
      path,
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        debugPrint('ICON ERROR: $path => $error');

        return SizedBox(
          width: size,
          height: size,
        );
      },
    );
  }

  BoxDecoration whiteCard({
    double radius = 18,
  }) {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: AppColors.teacherBorder,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.035),
          blurRadius: 14,
          offset: const Offset(0, 5),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.teacherBackground,
      child: SafeArea(
        child: RefreshIndicator(
          onRefresh: refreshDashboard,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                18,
                14,
                18,
                24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildHeader(),

                  const SizedBox(height: 22),

                  buildEarningsCard(),

                  const SizedBox(height: 16),

                  buildStats(),

                  const SizedBox(height: 16),

                  buildAvailabilityCard(),

                  const SizedBox(height: 16),

                  buildQuickActions(),

                  const SizedBox(height: 22),

                  Obx(() => buildSectionTitle(
                    'Booking requests',
                    'See all',
                    widget.onRequestsTap,
                    count: bookingController.errorMessage.value.isNotEmpty
                        ? '—'
                        : '${bookingController.pendingCount}',
                  )),

                  const SizedBox(height: 12),

                  // Same original card UI, filled with real pending bookings.
                  Obx(() {
                    final requests = pendingRequests.take(2).toList();
                    if (bookingController.isLoading.value &&
                        bookingController.bookings.isEmpty) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (bookingController.errorMessage.value.isNotEmpty) {
                      return dashboardNotice(
                        bookingController.errorMessage.value,
                      );
                    }
                    if (requests.isEmpty) {
                      return dashboardNotice('No pending booking requests.');
                    }
                    return Column(
                      children: List.generate(requests.length, (index) {
                        final request = requests[index];
                        final date = bookingDate(request);
                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: index == requests.length - 1 ? 0 : 10,
                          ),
                          child: buildBookingCard(
                            bookingId: '${request['id']}',
                            initials: 'S',
                            name: bookingStudent(request),
                            subject: 'Booking #${request['id']} · '
                                '${request['duration_minutes']} min',
                            date: describeDate(date),
                            time: date == null
                                ? 'Time unavailable'
                                : bookingController.formatTime(date),
                            price: 'Fee N/A',
                            avatarBackground: AppColors.teacherCyanLight,
                            avatarText: AppColors.teacherDark,
                          ),
                        );
                      }),
                    );
                  }),

                  const SizedBox(height: 22),

                  buildSectionTitle(
                    'Upcoming sessions',
                    'Schedule',
                    widget.onScheduleTap,
                  ),

                  const SizedBox(height: 12),

                  Obx(() {
                    final sessions =
                    bookingController.upcomingSessions.take(2).toList();
                    if (bookingController.isLoading.value &&
                        bookingController.bookings.isEmpty) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (bookingController.errorMessage.value.isNotEmpty) {
                      return dashboardNotice(
                        bookingController.errorMessage.value,
                      );
                    }
                    if (sessions.isEmpty) {
                      return dashboardNotice('No upcoming confirmed sessions.');
                    }
                    return Column(
                      children: List.generate(sessions.length, (index) {
                        final booking = sessions[index];
                        final date = bookingDate(booking);
                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: index == sessions.length - 1 ? 0 : 10,
                          ),
                          child: buildSessionCard(
                            time: date == null
                                ? '--:--'
                                : bookingController.formatTime(date),
                            initials: 'S',
                            name: bookingStudent(booking),
                            subject: '${describeDate(date)} · '
                                'Booking #${booking['id']}',
                            highlighted: index == 0,
                            duration: '${booking['duration_minutes']} min',
                          ),
                        );
                      }),
                    );
                  }),

                  const SizedBox(height: 22),

                  buildSectionTitle(
                    'Latest review',
                    'All reviews',
                    widget.onReviewsTap,
                  ),

                  const SizedBox(height: 12),

                  buildReviewCard(),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // TEACHER HEADER
  Widget buildHeader() {
    return Obx(() {
      final name = teacherName;
      final initials = teacherInitials;

      return Row(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor:
            AppColors.teacherPurpleLight,
            child: Text(
              initials,
              style: const TextStyle(
                color: AppColors.teacherPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Assalam o alaikum',
                  style: TextStyle(
                    color: AppColors.teacherMuted,
                    fontSize: 12,
                  ),
                ),

                const SizedBox(height: 2),

                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 19,
                    color: AppColors.teacherDark,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),

          InkWell(
            onTap: () {
              showInfo(
                'Notifications API will be connected later',
              );
            },
            child: Container(
              width: 46,
              height: 42,
              alignment: Alignment.center,
              decoration: whiteCard(radius: 14),
              child: figmaIcon(
                AppAssets.teacherNotifications,
                size: 23,
              ),
            ),
          ),
        ],
      );
    });
  }

  // EARNINGS CARD
  Widget buildEarningsCard() {
    // Same Figma earnings card. No money/earnings can be inferred
    // from bookings: the backend has no verified payments ledger.
    const heights = <double>[4, 4, 4, 4, 4, 4, 4];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        20, 17, 20, 17,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.teacherPrimary,
            Color(0xFF344FB7),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Earnings this month',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(
                    alpha: 0.17,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Unverified',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          const Text(
            'PKR —',
            style: TextStyle(
              fontSize: 31,
              color: Colors.white,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.2,
            ),
          ),

          const SizedBox(height: 12),

          SizedBox(
            height: 37,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(
                heights.length,
                    (index) {
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: index == heights.length - 1
                            ? 0
                            : 6,
                      ),
                      child: Container(
                        height: heights[index],
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.25),
                          borderRadius:
                          const BorderRadius.vertical(
                            top: Radius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          const SizedBox(height: 9),

          const Row(
            mainAxisAlignment:
            MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'No verified earnings yet',
                style: TextStyle(
                  color: Color(0xFFDADFFF),
                  fontSize: 11,
                ),
              ),
              Text(
                'Payments not integrated',
                style: TextStyle(
                  color: Color(0xFFDADFFF),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // STATS
  Widget buildStats() {
    return Obx(() {
      // Subscribe to changes from the real booking list.
      bookingController.bookings.length;
      return Row(
        children: [
          Expanded(
            child: buildStatCard(
              value: bookingController.errorMessage.value.isEmpty
                  ? '$sessionsThisWeek' : '—',
              label: 'Sessions this\nweek',
              icon: AppAssets.teacherSchedule,
              iconBackground:
              AppColors.teacherPurpleLight,
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: buildStatCard(
              value: bookingController.errorMessage.value.isEmpty
                  ? '$uniqueStudents' : '—',
              label: 'Students',
              icon: AppAssets.teacherStudents,
              iconBackground:
              AppColors.teacherCyanLight,
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: buildStatCard(
              value: '—',
              label: 'Rating',
              icon: AppAssets.teacherRatings,
              iconBackground:
              AppColors.teacherAvatarYellow,
            ),
          ),
        ],
      );
    });
  }

  Widget buildStatCard({
    required String value,
    required String label,
    required String icon,
    required Color iconBackground,
  }) {
    return Container(
      height: 112,
      padding: const EdgeInsets.all(12),
      decoration: whiteCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 31,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(10),
            ),
            child: figmaIcon(
              icon,
              size: 19,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              height: 1,
              fontWeight: FontWeight.w800,
              color: AppColors.teacherDark,
            ),
          ),

          const SizedBox(height: 4),

          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.teacherMuted,
                fontSize: 11,
                height: 1.1,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ACCEPTING NEW BOOKINGS TOGGLE
  Widget buildAvailabilityCard() {
    // The current backend has no teacher availability/slots endpoint.
    // Preserve the Figma switch, but never invent a teacher-provided slot.
    const accepting = false;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 13,
      ),
      decoration: whiteCard(),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.teacherGreenLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: figmaIcon(
              AppAssets.teacherAvailability,
              size: 23,
            ),
          ),

          const SizedBox(width: 11),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Availability not configured',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.teacherDark,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 3),

                const Text(
                  'Next free slot: Not available',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.teacherMuted,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          InkWell(
            onTap: () => showInfo(
              'Teacher availability needs a backend endpoint before you can publish slots.',
            ),
            borderRadius: BorderRadius.circular(25),
            child: AnimatedContainer(
              duration:
              const Duration(milliseconds: 180),
              width: 43,
              height: 25,
              padding: const EdgeInsets.all(3),
              alignment: accepting
                  ? Alignment.centerRight
                  : Alignment.centerLeft,
              decoration: BoxDecoration(
                color: accepting
                    ? AppColors.teacherPrimary
                    : AppColors.teacherBorder,
                borderRadius: BorderRadius.circular(25),
              ),
              child: Container(
                width: 19,
                height: 19,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // FOUR QUICK ACTIONS
  Widget buildQuickActions() {
    return Row(
      children: [
        buildQuickAction(
          title: 'Availability',
          icon: AppAssets.teacherAvailability,
          iconBackground:
          AppColors.teacherPurpleLight,
          onTap: widget.onScheduleTap,
        ),

        buildQuickAction(
          title: 'Edit profile',
          icon: AppAssets.teacherEditProfile,
          iconBackground:
          AppColors.teacherCyanLight,
          onTap: widget.onProfileTap,
        ),

        buildQuickAction(
          title: 'Insights',
          icon: AppAssets.teacherInsights,
          iconBackground:
          AppColors.teacherGreenLight,
          onTap: widget.onInsightsTap,
        ),

        buildQuickAction(
          title: 'Messages',
          icon: AppAssets.teacherMessages,
          iconBackground:
          AppColors.teacherPurpleLight,
          onTap: () {
            showInfo(
              'Messages screen will be connected later',
            );
          },
        ),
      ],
    );
  }

  Widget buildQuickAction({
    required String title,
    required String icon,
    required Color iconBackground,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          children: [
            Container(
              width: 55,
              height: 47,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: iconBackground,
                borderRadius: BorderRadius.circular(13),
              ),
              child: figmaIcon(
                icon,
                size: 25,
              ),
            ),

            const SizedBox(height: 7),

            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.teacherDark,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // SECTION TITLE
  Widget buildSectionTitle(
      String title,
      String action,
      VoidCallback onTap, {
        String? count,
      }) {
    return Row(
      children: [
        Flexible(
          child: Text(
            title,
            style: const TextStyle(
              color: AppColors.teacherDark,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),

        if (count != null) ...[
          const SizedBox(width: 7),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 9,
              vertical: 2,
            ),
            decoration: BoxDecoration(
              color: AppColors.teacherPrimary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              count,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],

        const Spacer(),

        InkWell(
          onTap: onTap,
          child: Text(
            action,
            style: const TextStyle(
              color: AppColors.teacherDark,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  // BOOKING REQUEST CARD
  Widget buildBookingCard({
    required String bookingId,
    required String initials,
    required String name,
    required String subject,
    required String date,
    required String time,
    required String price,
    required Color avatarBackground,
    required Color avatarText,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: whiteCard(),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: avatarBackground,
                child: Text(
                  initials,
                  style: TextStyle(
                    color: avatarText,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.teacherDark,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 3),

                    Text(
                      subject,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.teacherMuted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 7),

              Text(
                price,
                style: const TextStyle(
                  color: AppColors.teacherDark,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),

          const SizedBox(height: 13),

          Wrap(
            spacing: 18,
            runSpacing: 8,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  figmaIcon(
                    AppAssets.teacherSchedule,
                    size: 15,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    date,
                    style: const TextStyle(
                      color: AppColors.teacherMuted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),

              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  figmaIcon(
                    AppAssets.teacherClock,
                    size: 15,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    time,
                    style: const TextStyle(
                      color: AppColors.teacherMuted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 13),

          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: isUpdatingBooking
                      ? null
                      : () => decideBooking(bookingId, accept: false),
                  child: Container(
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(
                        color: AppColors.teacherBorder,
                      ),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Text(
                      'Decline',
                      style: TextStyle(
                        color: AppColors.teacherDark,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 9),

              Expanded(
                child: InkWell(
                  onTap: isUpdatingBooking
                      ? null
                      : () => decideBooking(bookingId, accept: true),
                  child: Container(
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.teacherGreen,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Text(
                      'Accept',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // UPCOMING SESSION CARD
  Widget buildSessionCard({
    required String time,
    required String initials,
    required String name,
    required String subject,
    required bool highlighted,
    String duration = '60 min',
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 13,
      ),
      decoration: whiteCard(),
      child: Row(
        children: [
          SizedBox(
            width: 70,
            child: Column(
              children: [
                Text(
                  time,
                  style: const TextStyle(
                    color: AppColors.teacherDark,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  duration,
                  style: TextStyle(
                    color: AppColors.teacherMuted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          Container(
            width: 1,
            height: 37,
            color: AppColors.teacherBorder,
          ),

          const SizedBox(width: 12),

          CircleAvatar(
            radius: 17,
            backgroundColor: highlighted
                ? AppColors.teacherGreenLight
                : AppColors.teacherAvatarYellow,
            child: Text(
              initials,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: highlighted
                    ? AppColors.teacherGreen
                    : AppColors.teacherDark,
              ),
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.teacherDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  subject,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.teacherMuted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          if (highlighted)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: AppColors.teacherPurpleLight,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Next',
                style: TextStyle(
                  color: AppColors.teacherPrimary,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }

  // LATEST REVIEW — Figma card composition preserved.
  // The deployed backend has no reviews API/database yet.
  Widget buildReviewCard() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: whiteCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 19,
                backgroundColor: AppColors.teacherAvatarYellow,
                child: Text(
                  '—',
                  style: TextStyle(
                    color: AppColors.teacherDark,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'No verified reviews',
                      style: TextStyle(
                        color: AppColors.teacherDark,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Reviews API not configured',
                      style: TextStyle(
                        color: AppColors.teacherMuted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              figmaIcon(AppAssets.teacherRatings, size: 17),
              const SizedBox(width: 5),
              const Text(
                '—',
                style: TextStyle(
                  color: AppColors.teacherDark,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Real student reviews will show here after review storage and API endpoints are deployed.',
            style: TextStyle(
              color: AppColors.teacherDark,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget dashboardNotice(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: whiteCard(),
      child: Text(
        message,
        style: const TextStyle(
          color: AppColors.teacherMuted,
          fontSize: 12,
        ),
      ),
    );
  }
}
