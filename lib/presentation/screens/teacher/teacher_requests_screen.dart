
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:learnova/core/theme/app_colors.dart';
import 'package:learnova/data/models/teacher_booking_request_model.dart';
import 'package:learnova/presentation/controllers/teacher_controller.dart';

import 'teacher_request_details_screen.dart';

class TeacherRequestsScreen extends StatefulWidget {
  const TeacherRequestsScreen({super.key});

  @override
  State<TeacherRequestsScreen> createState() =>
      _TeacherRequestsScreenState();
}

class _TeacherRequestsScreenState
    extends State<TeacherRequestsScreen> {
  final TeacherController controller =
  Get.isRegistered<TeacherController>()
      ? Get.find<TeacherController>()
      : Get.put(TeacherController());

  final List<String> tabs = [
    'Pending',
    'Accepted',
    'Cancelled',
    'Completed',
  ];

  int selectedTab = 0;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) controller.loadRequests();
    });
  }

  Future<void> refreshRequests() async {
    await controller.loadRequests();
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // UPDATE REQUEST ON BACKEND
  Future<void> updateBooking(
      TeacherBookingRequest request,
      String action,
      ) async {
    if (controller.isUpdatingRequest.value) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          action == 'Accepted'
              ? 'Accept request?'
              : 'Cancel request?',
        ),
        content: Text(
          action == 'Accepted'
              ? 'Accept booking #${request.id}?'
              : 'Cancel booking #${request.id}?',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('Back'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (!mounted || confirm != true) return;

    final success = await controller.updateRequest(
      request.id,
      action == 'Accepted' ? 'Accepted' : 'Rejected',
    );

    if (!mounted) return;

    showMessage(
      success
          ? 'Booking updated successfully'
          : controller.requestError.value,
    );
  }

  Future<void> openDetails(
      TeacherBookingRequest request,
      ) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TeacherRequestDetailsScreen(
          request: request,
        ),
      ),
    );

    if (mounted) await refreshRequests();
  }

  Widget buildTabs() {
    return Row(
      children: List.generate(tabs.length, (index) {
        final selected = selectedTab == index;

        return Expanded(
          child: InkWell(
            onTap: () {
              setState(() => selectedTab = index);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(
                vertical: 15,
              ),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: selected
                        ? AppColors.teacherPrimary
                        : AppColors.teacherBorder,
                    width: selected ? 2.5 : 1,
                  ),
                ),
              ),
              child: Text(
                tabs[index],
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected
                      ? FontWeight.bold
                      : FontWeight.normal,
                  color: selected
                      ? AppColors.teacherPrimary
                      : AppColors.teacherMuted,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget buildRequestCard(
      TeacherBookingRequest request,
      ) {
    final pending = request.status == 'Pending';

    return InkWell(
      onTap: () => openDetails(request),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: AppColors.teacherBorder,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 23,
                  backgroundColor: request.avatarBackground,
                  child: Text(
                    request.initials,
                    style: TextStyle(
                      color: request.avatarText,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.teacherDark,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        request.subject,
                        style: const TextStyle(
                          color: AppColors.teacherMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: pending
                        ? AppColors.teacherYellowLight
                        : AppColors.teacherPurpleLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    request.status,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppColors.teacherDark,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            const Divider(
              color: AppColors.teacherBorder,
            ),

            const SizedBox(height: 10),

            Text(
              '${request.fullDate}  ·  ${request.time}',
              style: const TextStyle(
                color: AppColors.teacherDark,
                fontSize: 12,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              '${request.duration}  ·  ${request.sessionType}',
              style: const TextStyle(
                color: AppColors.teacherMuted,
                fontSize: 11,
              ),
            ),

            if (request.notes.isNotEmpty) ...[
              const SizedBox(height: 10),

              Text(
                request.notes,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.teacherMuted,
                  fontSize: 12,
                ),
              ),
            ],

            const SizedBox(height: 14),

            if (pending)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => updateBooking(
                        request,
                        'Rejected',
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => updateBooking(
                        request,
                        'Accepted',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                        AppColors.teacherPrimary,
                        foregroundColor: AppColors.white,
                      ),
                      child: const Text('Accept'),
                    ),
                  ),
                ],
              )
            else
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => openDetails(request),
                  child: const Text('View details'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget buildList() {
    return Obx(() {
      final loading = controller.isRequestsLoading.value;
      final error = controller.requestError.value;

      final selectedStatus = tabs[selectedTab];

      final requests = controller.requests.where((request) {
        return request.status == selectedStatus;
      }).toList();

      if (loading && controller.requests.isEmpty) {
        return const Center(
          child: CircularProgressIndicator(
            color: AppColors.teacherPrimary,
          ),
        );
      }

      if (error.isNotEmpty && requests.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                error,
                textAlign: TextAlign.center,
              ),

              TextButton(
                onPressed: refreshRequests,
                child: const Text('Try again'),
              ),
            ],
          ),
        );
      }

      if (requests.isEmpty) {
        return RefreshIndicator(
          onRefresh: refreshRequests,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              SizedBox(
                height: 300,
                child: Center(
                  child: Text(
                    'No ${selectedStatus.toLowerCase()} requests',
                    style: const TextStyle(
                      color: AppColors.teacherMuted,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: refreshRequests,
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          itemCount: requests.length,
          separatorBuilder: (_, _) =>
          const SizedBox(height: 12),
          itemBuilder: (_, index) =>
              buildRequestCard(requests[index]),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.teacherBackground,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Booking Requests',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: AppColors.teacherDark,
                      ),
                    ),
                  ),

                  TextButton(
                    onPressed: refreshRequests,
                    child: const Text('Refresh'),
                  ),
                ],
              ),
            ),

            buildTabs(),

            Expanded(child: buildList()),
          ],
        ),
      ),
    );
  }
}
