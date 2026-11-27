
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:learnova/core/theme/app_colors.dart';
import 'package:learnova/data/models/teacher_booking_request_model.dart';
import 'package:learnova/presentation/controllers/teacher_controller.dart';

class TeacherRequestDetailsScreen extends StatefulWidget {
  final TeacherBookingRequest request;

  const TeacherRequestDetailsScreen({
    super.key,
    required this.request,
  });

  @override
  State<TeacherRequestDetailsScreen> createState() =>
      _TeacherRequestDetailsScreenState();
}

class _TeacherRequestDetailsScreenState
    extends State<TeacherRequestDetailsScreen> {
  final TeacherController controller =
  Get.find<TeacherController>();

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> updateBooking(String action) async {
    if (controller.isUpdatingRequest.value) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          action == 'Accepted'
              ? 'Accept this booking?'
              : 'Cancel this booking?',
        ),
        content: Text(
          'Booking #${widget.request.id}\n'
              'Student: ${widget.request.name}',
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

    if (!mounted || confirmed != true) return;

    final success = await controller.updateRequest(
      widget.request.id,
      action,
    );

    if (!mounted) return;

    if (success) {
      Navigator.pop(context, true);
    } else {
      showMessage(controller.requestError.value);
    }
  }

  Widget detailRow(
      String label,
      String value,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 105,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.teacherMuted,
                fontSize: 12,
              ),
            ),
          ),

          Expanded(
            child: Text(
              value.isEmpty ? 'Not provided' : value,
              style: const TextStyle(
                color: AppColors.teacherDark,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildStudentCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.teacherBorder,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor:
            widget.request.avatarBackground,
            child: Text(
              widget.request.initials,
              style: TextStyle(
                color: widget.request.avatarText,
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
          ),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  widget.request.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.teacherDark,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  widget.request.subject,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.teacherMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildSessionCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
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
          const Text(
            'Session details',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.teacherDark,
            ),
          ),

          const SizedBox(height: 18),

          detailRow(
            'Booking ID',
            widget.request.id,
          ),

          detailRow(
            'Status',
            widget.request.status,
          ),

          detailRow(
            'Date',
            widget.request.fullDate,
          ),

          detailRow(
            'Start time',
            widget.request.time,
          ),

          detailRow(
            'End time',
            widget.request.endTime,
          ),

          detailRow(
            'Duration',
            widget.request.duration,
          ),

          // Type and price are not included
          // in the current backend booking response.
          detailRow(
            'Session fee',
            'Not available',
          ),
        ],
      ),
    );
  }

  Widget buildNotesCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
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
          const Text(
            'Student notes',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.teacherDark,
            ),
          ),

          const SizedBox(height: 12),

          Text(
            widget.request.notes.isEmpty
                ? 'No notes provided'
                : widget.request.notes,
            style: const TextStyle(
              fontSize: 13,
              height: 1.5,
              color: AppColors.teacherMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildActions() {
    if (widget.request.status != 'Pending') {
      return const SizedBox.shrink();
    }

    return Obx(() {
      final loading = controller.isUpdatingRequest.value;

      return Container(
        padding: const EdgeInsets.all(16),
        color: AppColors.white,
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: loading
                    ? null
                    : () => updateBooking('Rejected'),
                child: const Text('Cancel'),
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: ElevatedButton(
                onPressed: loading
                    ? null
                    : () => updateBooking('Accepted'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.teacherPrimary,
                  foregroundColor: AppColors.white,
                ),
                child: loading
                    ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    color: AppColors.white,
                    strokeWidth: 2,
                  ),
                )
                    : const Text('Accept Request'),
              ),
            ),
          ],
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.teacherBackground,

      appBar: AppBar(
        title: const Text('Request Details'),
        backgroundColor: AppColors.teacherBackground,
      ),

      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(18),
                children: [
                  buildStudentCard(),

                  const SizedBox(height: 18),

                  buildSessionCard(),

                  const SizedBox(height: 18),

                  buildNotesCard(),
                ],
              ),
            ),

            buildActions(),
          ],
        ),
      ),
    );
  }
}
