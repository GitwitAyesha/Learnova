
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:learnova/core/theme/app_colors.dart';
import 'package:learnova/presentation/controllers/auth_controller.dart';
import 'package:learnova/data/repositories/student_repository_impl.dart';
import 'package:learnova/data/repositories/teacher_repository_impl.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() =>
      _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final AuthController authController =
  Get.find<AuthController>();

  final StudentRepositoryImpl studentRepository =
  StudentRepositoryImpl();

  final TeacherRepositoryImpl teacherRepository =
  TeacherRepositoryImpl();

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final bioController = TextEditingController();
  final expertiseController = TextEditingController();
  final rateController = TextEditingController();

  bool isSaving = false;

  bool get isTeacher {
    final role = authController.userProfile['role']
        ?.toString()
        .toLowerCase() ??
        '';

    return role == 'teacher';
  }

  @override
  void initState() {
    super.initState();

    final profile = authController.userProfile;

    nameController.text =
        profile['full_name']?.toString() ?? '';

    phoneController.text =
        profile['phone']?.toString() ?? '';

    bioController.text =
        profile['bio']?.toString() ?? '';

    expertiseController.text =
        profile['expertise']?.toString() ?? '';

    rateController.text =
        profile['hourly_rate']?.toString() ?? '';
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    bioController.dispose();
    expertiseController.dispose();
    rateController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> saveProfile() async {
    if (isSaving) return;

    final name = nameController.text.trim();
    final phone = phoneController.text.trim();
    final bio = bioController.text.trim();
    final expertise = expertiseController.text.trim();
    final rateText = rateController.text.trim();

    if (name.length < 2 || name.length > 120) {
      showMessage('Name must contain 2–120 characters');
      return;
    }

    if (phone.length > 24) {
      showMessage('Phone number is too long');
      return;
    }

    if (bio.length > 3000) {
      showMessage('Bio must be under 3000 characters');
      return;
    }

    int? hourlyRate;

    if (isTeacher) {
      if (expertise.length > 255) {
        showMessage('Expertise must be under 255 characters');
        return;
      }

      if (rateText.isNotEmpty) {
        hourlyRate = int.tryParse(rateText);

        if (hourlyRate == null ||
            hourlyRate < 0 ||
            hourlyRate > 1000000) {
          showMessage('Enter a valid hourly rate');
          return;
        }
      }
    }

    setState(() {
      isSaving = true;
    });

    try {
      if (isTeacher) {
        await teacherRepository.updateProfile(
          fullName: name,
          phone: phone,
          bio: bio,
          expertise: expertise,
          hourlyRate: hourlyRate,
        );
      } else {
        await studentRepository.updateProfile(
          fullName: name,
          phone: phone,
          bio: bio,
        );
      }

      // Refresh real user data from FastAPI.
      final refreshed = await authController.getProfile();

      if (!refreshed) {
        throw Exception(
          'Saved, but failed to refresh profile',
        );
      }

      if (!mounted) return;

      showMessage('Profile updated successfully');

      Navigator.pop(context, true);
    } catch (error) {
      showMessage(
        error.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  Widget buildField({
    required String label,
    required TextEditingController controller,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    bool readOnly = false,
    int? maxLength,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.dark,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 9),

          TextField(
            controller: controller,
            maxLines: maxLines,
            maxLength: maxLength,
            readOnly: readOnly,
            keyboardType: keyboardType,
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: const BorderSide(
                  color: AppColors.border,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = authController.userProfile;

    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text('Edit Profile'),
        backgroundColor: AppColors.background,
      ),

      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildField(
                      label: 'Full Name',
                      controller: nameController,
                      maxLength: 120,
                    ),

                    buildField(
                      label: 'Phone Number',
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      maxLength: 24,
                    ),

                    buildField(
                      label: 'Bio',
                      controller: bioController,
                      maxLines: 4,
                      maxLength: 3000,
                    ),

                    if (isTeacher) ...[
                      buildField(
                        label: 'Expertise',
                        controller: expertiseController,
                        maxLength: 255,
                      ),

                      buildField(
                        label: 'Hourly Rate (PKR)',
                        controller: rateController,
                        keyboardType: TextInputType.number,
                      ),
                    ],

                    const Text(
                      'Email address',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.dark,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      profile['email']?.toString() ?? '',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: isSaving ? null : saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                  ),
                  child: isSaving
                      ? const CircularProgressIndicator(
                    color: AppColors.white,
                  )
                      : const Text('Save Changes'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
