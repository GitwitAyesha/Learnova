
import 'package:flutter/material.dart';

import 'package:learnova/core/theme/app_colors.dart';
import 'package:learnova/data/models/student_resource_model.dart';
import 'package:learnova/presentation/widgets/student_ui.dart';

import 'student_resource_checkout_screen.dart';

class StudentResourceDetailsScreen extends StatelessWidget {
  final StudentResourceModel resource;

  const StudentResourceDetailsScreen({
    super.key,
    required this.resource,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Resource details'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(18),
                children: [
                  Container(
                    height: 125,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.studentCyanSurface,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Text(
                      'Learning Resource',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  StudentUi.pill(resource.type),

                  const SizedBox(height: 12),

                  StudentUi.title(resource.title),

                  const SizedBox(height: 8),

                  StudentUi.subtitle(
                    'Listing #${resource.id}',
                  ),

                  const SizedBox(height: 25),

                  StudentUi.title('About this resource'),

                  const SizedBox(height: 10),

                  Text(
                    resource.description.isEmpty
                        ? 'No description provided.'
                        : resource.description,
                    style: const TextStyle(
                      height: 1.5,
                      color: AppColors.dark,
                      fontSize: 13,
                    ),
                  ),

                  const SizedBox(height: 24),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: StudentUi.card(),
                    child: Column(
                      children: [
                        StudentUi.detail(
                          'Category',
                          resource.type,
                        ),
                        StudentUi.detail(
                          'Seller ID',
                          resource.sellerId?.toString() ??
                              'Unknown',
                        ),
                        StudentUi.detail(
                          'Price',
                          'PKR ${resource.price}',
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  StudentUi.subtitle(
                    'File download and preview are not '
                        'supported by the backend yet.',
                  ),
                ],
              ),
            ),

            Container(
              color: AppColors.white,
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: StudentUi.title(
                      'PKR ${resource.price}',
                    ),
                  ),
                  StudentUi.button(
                    'Continue',
                        () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              StudentResourceCheckoutScreen(
                                resource: resource,
                              ),
                        ),
                      );
                    },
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
