
import 'package:flutter/material.dart';

import 'package:learnova/core/theme/app_colors.dart';
import 'package:learnova/core/services/learnova_api_client.dart';

class StudentCreateListingScreen extends StatefulWidget {
  const StudentCreateListingScreen({super.key});

  @override
  State<StudentCreateListingScreen> createState() =>
      _StudentCreateListingScreenState();
}

class _StudentCreateListingScreenState
    extends State<StudentCreateListingScreen> {
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final priceController = TextEditingController();

  final LearnovaApiClient api = LearnovaApiClient();

  String selectedCategory = 'Notes';
  bool isSaving = false;

  final categories = [
    'Notes',
    'Study Guide',
    'UI Template',
    'Starter Project',
    'Other',
  ];

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> createListing() async {
    if (isSaving) return;

    final title = titleController.text.trim();
    final description = descriptionController.text.trim();
    final price = int.tryParse(priceController.text.trim());

    if (title.length < 3 || title.length > 150) {
      showMessage('Title must contain 3–150 characters');
      return;
    }

    if (description.length < 10 ||
        description.length > 5000) {
      showMessage('Description must contain 10–5000 characters');
      return;
    }

    if (price == null || price < 0 || price > 10000000) {
      showMessage('Enter a valid price in PKR');
      return;
    }

    setState(() => isSaving = true);

    try {
      await api.post(
        '/api/marketplace/listings',
        {
          'title': title,
          'description': description,
          'category': selectedCategory,
          'price_pkr': price,
        },
      );

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      showMessage('Failed to create listing: $error');
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  Widget inputField({
    required String label,
    required TextEditingController controller,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.dark,
          ),
        ),
        const SizedBox(height: 9),
        TextField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Sell a resource'),
        backgroundColor: AppColors.background,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const Text(
                    'Create a listing',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: AppColors.dark,
                    ),
                  ),
                  const SizedBox(height: 9),
                  const Text(
                    'Add your resource details. '
                        'File uploading will be added separately.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 24),
                  inputField(
                    label: 'Resource title',
                    controller: titleController,
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Category',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.dark,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: DropdownButton<String>(
                      value: selectedCategory,
                      isExpanded: true,
                      underline: const SizedBox.shrink(),
                      items: categories.map((category) {
                        return DropdownMenuItem(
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
                  ),
                  const SizedBox(height: 20),
                  inputField(
                    label: 'Description',
                    controller: descriptionController,
                    maxLines: 5,
                  ),
                  const SizedBox(height: 20),
                  inputField(
                    label: 'Price (PKR)',
                    controller: priceController,
                    keyboardType: TextInputType.number,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: isSaving ? null : createListing,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                  ),
                  child: isSaving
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
    );
  }
}
