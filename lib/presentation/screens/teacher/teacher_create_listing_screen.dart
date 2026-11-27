
import 'package:flutter/material.dart';

import 'package:learnova/core/theme/app_colors.dart';
import 'package:learnova/data/repositories/teacher_repository_impl.dart';

class TeacherCreateListingScreen extends StatefulWidget {
  const TeacherCreateListingScreen({super.key});

  @override
  State<TeacherCreateListingScreen> createState() =>
      _TeacherCreateListingScreenState();
}

class _TeacherCreateListingScreenState
    extends State<TeacherCreateListingScreen> {
  final TeacherRepositoryImpl repository =
  TeacherRepositoryImpl();

  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final priceController = TextEditingController();

  final formKey = GlobalKey<FormState>();

  String selectedCategory = 'Notes';
  bool isSubmitting = false;

  final categories = [
    'Notes',
    'Study Guide',
    'UI Template',
    'Starter Project',
  ];

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    super.dispose();
  }

  Future<void> createListing() async {
    if (isSubmitting) return;

    if (!(formKey.currentState?.validate() ?? false)) {
      return;
    }

    final price = int.parse(
      priceController.text.trim(),
    );

    setState(() {
      isSubmitting = true;
    });

    try {
      final response = await repository.createListing(
        title: titleController.text.trim(),
        description: descriptionController.text.trim(),
        category: selectedCategory,
        pricePkr: price,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Listing #${response['id']} created successfully',
          ),
        ),
      );

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.toString().replaceFirst('Exception: ', ''),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSubmitting = false;
        });
      }
    }
  }

  Widget buildField({
    required String label,
    required TextEditingController controller,
    required String? Function(String?) validator,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.teacherDark,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 9),

          TextFormField(
            controller: controller,
            validator: validator,
            maxLines: maxLines,
            keyboardType: keyboardType,
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.teacherBackground,

      appBar: AppBar(
        title: const Text('Sell a resource'),
        backgroundColor: AppColors.teacherBackground,
      ),

      body: SafeArea(
        child: Form(
          key: formKey,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(18),
                  children: [
                    const Text(
                      'Create a marketplace listing',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: AppColors.teacherDark,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Publish your resource details to Learnova.',
                      style: TextStyle(
                        color: AppColors.teacherMuted,
                      ),
                    ),

                    const SizedBox(height: 24),

                    buildField(
                      label: 'Title',
                      controller: titleController,
                      validator: (value) {
                        final length = value?.trim().length ?? 0;

                        if (length < 3 || length > 150) {
                          return 'Title must be 3–150 characters';
                        }

                        return null;
                      },
                    ),

                    buildField(
                      label: 'Description',
                      controller: descriptionController,
                      maxLines: 5,
                      validator: (value) {
                        final length = value?.trim().length ?? 0;

                        if (length < 10 || length > 5000) {
                          return 'Description must be 10–5000 characters';
                        }

                        return null;
                      },
                    ),

                    const Text(
                      'Category',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.teacherDark,
                      ),
                    ),

                    const SizedBox(height: 10),

                    DropdownButtonFormField<String>(
                      initialValue: selectedCategory,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: categories.map((category) {
                        return DropdownMenuItem<String>(
                          value: category,
                          child: Text(category),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            selectedCategory = value;
                          });
                        }
                      },
                    ),

                    const SizedBox(height: 22),

                    buildField(
                      label: 'Price (PKR)',
                      controller: priceController,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        final price = int.tryParse(
                          value?.trim() ?? '',
                        );

                        if (price == null ||
                            price < 0 ||
                            price > 10000000) {
                          return 'Enter a valid price';
                        }

                        return null;
                      },
                    ),

                    const Text(
                      'Only the listing details are saved. '
                          'Actual file upload and paid delivery '
                          'will be implemented separately.',
                      style: TextStyle(
                        color: AppColors.teacherMuted,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              Container(
                padding: const EdgeInsets.all(16),
                color: AppColors.white,
                child: SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed:
                    isSubmitting ? null : createListing,
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                      AppColors.teacherPrimary,
                      foregroundColor: AppColors.white,
                    ),
                    child: isSubmitting
                        ? const CircularProgressIndicator(
                      color: AppColors.white,
                    )
                        : const Text('Publish listing'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
