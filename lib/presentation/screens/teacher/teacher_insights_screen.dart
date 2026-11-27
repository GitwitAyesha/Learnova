
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:learnova/core/theme/app_colors.dart';
import 'package:learnova/presentation/controllers/teacher_booking_overview_controller.dart';

class TeacherInsightsScreen extends StatefulWidget {
  final int initialTab;
  final VoidCallback? onBack;

  const TeacherInsightsScreen({
    super.key,
    this.initialTab = 0,
    this.onBack,
  });

  @override
  State<TeacherInsightsScreen> createState() =>
      _TeacherInsightsScreenState();
}

class _TeacherInsightsScreenState
    extends State<TeacherInsightsScreen> {

  final TeacherBookingOverviewController controller =
  Get.isRegistered<TeacherBookingOverviewController>()
      ? Get.find<TeacherBookingOverviewController>()
      : Get.put(TeacherBookingOverviewController());

  late int selectedTab;

  final List<String> tabs = [
    'Earnings',
    'Reviews',
    'Performance',
  ];

  @override
  void initState() {
    super.initState();

    // 0 = Earnings, 1 = Reviews, 2 = Performance
    selectedTab = widget.initialTab.clamp(0, 2);
  }

  // HANDLE TAB CHANGES FROM PARENT
  @override
  void didUpdateWidget(covariant TeacherInsightsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.initialTab != widget.initialTab) {
      selectedTab = widget.initialTab.clamp(0, 2);
    }
  }

  // REAL API BOOKINGS
  List<Map<String, dynamic>> get allBookings =>
      controller.bookings.toList();

  String statusOf(Map<String, dynamic> booking) {
    return booking['status']
        ?.toString()
        .toLowerCase() ??
        '';
  }

  DateTime? createdAt(Map<String, dynamic> booking) {
    return DateTime.tryParse(
      booking['created_at']?.toString() ?? '',
    )?.toLocal();
  }

  // REAL STATISTICS
  int get totalRequests => controller.totalBookings;

  int get pendingRequests => controller.pendingCount;

  int get confirmedRequests => controller.confirmedCount;

  int get completedSessions => controller.completedCount;

  int get cancelledRequests => controller.cancelledCount;

  int get resolvedRequests =>
      confirmedRequests +
          completedSessions +
          cancelledRequests;

  // CONFIRMED OR COMPLETED OUT OF RESOLVED BOOKINGS
  double get confirmedShare {
    if (resolvedRequests == 0) return 0;

    return ((confirmedRequests + completedSessions) /
        resolvedRequests) *
        100;
  }

  // COMPLETED OUT OF COMPLETED AND CANCELLED BOOKINGS
  double get completionRate => controller.completionRate;

  int get totalStudents => controller.totalStudents;

  // STUDENTS WITH MORE THAN ONE BOOKING
  int get repeatStudents {
    final Map<String, int> counts = {};

    for (final booking in allBookings) {
      final studentId = booking['student_id']?.toString();

      if (studentId == null || studentId.isEmpty) {
        continue;
      }

      counts[studentId] = (counts[studentId] ?? 0) + 1;
    }

    return counts.values
        .where((count) => count >= 2)
        .length;
  }

  double get repeatStudentRate {
    if (totalStudents == 0) return 0;

    return (repeatStudents / totalStudents) * 100;
  }

  int get last30DaysRequests {
    final cutoff = DateTime.now().subtract(
      const Duration(days: 30),
    );

    return allBookings.where((booking) {
      final date = createdAt(booking);

      return date != null && !date.isBefore(cutoff);
    }).length;
  }

  String percent(double value) {
    return '${value.toStringAsFixed(0)}%';
  }

  // FIGMA CARD DESIGN
  BoxDecoration cardDecoration() {
    return BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(17),
      border: Border.all(
        color: AppColors.teacherBorder,
      ),
    );
  }

  // HEADER WITH WORKING BACK BUTTON
  Widget buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        18, 18, 18, 17,
      ),
      child: Row(
        children: [
          InkWell(
            onTap: () {
              if (widget.onBack != null) {
                widget.onBack!();
              } else {
                Navigator.maybePop(context);
              }
            },
            child: const Padding(
              padding: EdgeInsets.all(5),
              child: Icon(
                Icons.arrow_back_ios_new,
                size: 18,
                color: AppColors.teacherDark,
              ),
            ),
          ),

          const SizedBox(width: 12),

          const Text(
            'Insights',
            style: TextStyle(
              color: AppColors.teacherDark,
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  // TOP TABS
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
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: isSelected
                        ? AppColors.teacherPrimary
                        : AppColors.teacherBorder,
                    width: isSelected ? 2 : 1,
                  ),
                ),
              ),
              child: Text(
                tabs[index],
                style: TextStyle(
                  color: isSelected
                      ? AppColors.teacherPrimary
                      : AppColors.teacherMuted,
                  fontSize: 13,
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

  // UNAVAILABLE DATA CARD
  Widget unavailableCard({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: cardDecoration(),
      child: Column(
        children: [
          Container(
            width: 55,
            height: 55,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.teacherPurpleLight,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(
              icon,
              size: 27,
              color: AppColors.teacherPrimary,
            ),
          ),

          const SizedBox(height: 16),

          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.teacherDark,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 9),

          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.teacherMuted,
              fontSize: 12,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  // TAB 0: EARNINGS
  Widget buildEarningsTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                AppColors.teacherPrimary,
                Color(0xFF344FB7),
              ],
            ),
            borderRadius: BorderRadius.circular(19),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Net earnings',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                ),
              ),

              SizedBox(height: 10),

              Text(
                'PKR —',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                ),
              ),

              SizedBox(height: 9),

              Text(
                'Verified earnings are not available yet',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        unavailableCard(
          icon: Icons.bar_chart,
          title: 'Monthly earnings',
          description:
          'Real monthly earnings will appear after '
              'payment integration is completed.',
        ),

        const SizedBox(height: 16),

        unavailableCard(
          icon: Icons.account_balance_wallet_outlined,
          title: 'Payout breakdown',
          description:
          'Session earnings, resource sales and '
              'withdrawal history will be available later.',
        ),
      ],
    );
  }

  // TAB 1: REVIEWS
  Widget buildReviewsTab() {
    return Column(
      children: [
        const SizedBox(height: 20),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: cardDecoration(),
          child: const Column(
            children: [
              Icon(
                Icons.star_outline,
                color: AppColors.teacherPrimary,
                size: 35,
              ),

              SizedBox(height: 10),

              Text(
                'Rating —',
                style: TextStyle(
                  color: AppColors.teacherDark,
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                ),
              ),

              SizedBox(height: 6),

              Text(
                'No verified rating available',
                style: TextStyle(
                  color: AppColors.teacherMuted,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        unavailableCard(
          icon: Icons.rate_review_outlined,
          title: 'Student reviews',
          description:
          'Real student reviews and ratings will '
              'appear when the Reviews API is integrated.',
        ),
      ],
    );
  }

  // PERFORMANCE METRIC CARD
  Widget metricCard({
    required String title,
    required String value,
    required IconData icon,
    required Color background,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 35,
            width: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: AppColors.teacherPrimary,
              size: 19,
            ),
          ),

          const SizedBox(height: 12),

          Text(
            value,
            style: const TextStyle(
              color: AppColors.teacherDark,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            title,
            style: const TextStyle(
              color: AppColors.teacherMuted,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // PERFORMANCE DETAILS ROW
  Widget detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.teacherMuted,
                fontSize: 12,
              ),
            ),
          ),

          Text(
            value,
            style: const TextStyle(
              color: AppColors.teacherDark,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // TAB 2: REAL PERFORMANCE
  Widget buildPerformanceTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),

        Row(
          children: [
            Expanded(
              child: metricCard(
                title: 'Confirmed share',
                value: percent(confirmedShare),
                icon: Icons.task_alt,
                background: AppColors.teacherGreenLight,
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: metricCard(
                title: 'Completion rate',
                value: percent(completionRate),
                icon: Icons.check_circle_outline,
                background: AppColors.teacherPurpleLight,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: metricCard(
                title: 'Repeat students',
                value: percent(repeatStudentRate),
                icon: Icons.people_outline,
                background: AppColors.teacherCyanLight,
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: metricCard(
                title: 'Total students',
                value: '$totalStudents',
                icon: Icons.school_outlined,
                background: AppColors.teacherAvatarYellow,
              ),
            ),
          ],
        ),

        const SizedBox(height: 22),

        const Text(
          'Booking performance',
          style: TextStyle(
            color: AppColors.teacherDark,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),

        const SizedBox(height: 12),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: cardDecoration(),
          child: Column(
            children: [
              detailRow(
                'Total booking requests',
                '$totalRequests',
              ),

              detailRow(
                'Requests in last 30 days',
                '$last30DaysRequests',
              ),

              detailRow(
                'Pending requests',
                '$pendingRequests',
              ),

              detailRow(
                'Confirmed sessions',
                '$confirmedRequests',
              ),

              detailRow(
                'Completed sessions',
                '$completedSessions',
              ),

              detailRow(
                'Cancelled bookings',
                '$cancelledRequests',
              ),

              detailRow(
                'Students with multiple bookings',
                '$repeatStudents',
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        Container(
          padding: const EdgeInsets.all(15),
          decoration: cardDecoration(),
          child: const Text(
            'These statistics are calculated using '
                'real booking data from the Learnova API. '
                'Payment and review statistics are not '
                'included yet.',
            style: TextStyle(
              color: AppColors.teacherMuted,
              fontSize: 11,
              height: 1.6,
            ),
          ),
        ),
      ],
    );
  }

  // MAIN SCREEN
  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.teacherBackground,
      child: SafeArea(
        child: Obx(() {
          final isLoading = controller.isLoading.value;
          final error = controller.errorMessage.value;
          final bookingCount = controller.bookings.length;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HEADING + BACK BUTTON
              buildHeader(),

              // EARNINGS / REVIEWS / PERFORMANCE TABS
              buildTabs(),

              // SELECTED TAB CONTENT
              Expanded(
                child: RefreshIndicator(
                  color: AppColors.teacherPrimary,
                  onRefresh: controller.loadBookings,
                  child: ListView(
                    physics:
                    const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(
                      18, 0, 18, 30,
                    ),
                    children: [
                      // LOADING
                      if (isLoading && bookingCount == 0)
                        const Padding(
                          padding: EdgeInsets.all(30),
                          child: Center(
                            child: CircularProgressIndicator(),
                          ),
                        )

                      // API ERROR
                      else if (error.isNotEmpty &&
                          bookingCount == 0)
                        Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            children: [
                              Text(
                                error,
                                textAlign: TextAlign.center,
                              ),

                              const SizedBox(height: 10),

                              TextButton(
                                onPressed: controller.loadBookings,
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        )

                      // REAL SCREEN CONTENT
                      else ...[
                          if (selectedTab == 0)
                            buildEarningsTab(),

                          if (selectedTab == 1)
                            buildReviewsTab(),

                          if (selectedTab == 2)
                            buildPerformanceTab(),
                        ],
                    ],
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
