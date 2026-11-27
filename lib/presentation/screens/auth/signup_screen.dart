
import 'package:flutter/material.dart';

<<<<<<< Updated upstream
import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
=======
import 'package:learnova/presentation/screens/student/student_main_screen.dart';
import 'package:learnova/presentation/screens/teacher/teacher_main_screen.dart';

import '../../controllers/auth_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_assets.dart';
>>>>>>> Stashed changes

import 'login_screen.dart';

class SignupScreen extends StatefulWidget {
  final String role;

  const SignupScreen({
    super.key,
    this.role = 'Student',
  });

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();

  bool isObscure = true;
<<<<<<< Updated upstream
  bool agreeToTerms = false;

  // Password strength
  int get passwordStrength {
    String password = passwordController.text;

    if (password.isEmpty) return 0;

    int strength = 0;

    if (password.length >= 8) strength++;
    if (RegExp(r'[A-Z]').hasMatch(password)) strength++;
    if (RegExp(r'[0-9]').hasMatch(password)) strength++;
    if (RegExp(r'[!@#$%^&*]').hasMatch(password)) strength++;

    return strength;
  }

  String get strengthText {
    if (passwordStrength == 0) return 'Not set';
    if (passwordStrength <= 1) return 'Weak';
    if (passwordStrength == 2) return 'Medium';
    return 'Strong';
  }

  @override
  void initState() {
    super.initState();

    passwordController.addListener(updatePasswordStrength);
  }

  void updatePasswordStrength() {
    setState(() {});
  }

  // Signup validation
  void validateSignup() {
    String name = nameController.text.trim();
    String email = emailController.text.trim();
    String phone = phoneController.text.trim();
    String password = passwordController.text;
=======
  bool acceptTerms = false;
  bool isSubmitting = false;

  // SIGNUP VALIDATION + API + ROLE NAVIGATION
  Future<void> validateSignup() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final phone = phoneController.text.trim();
    final password = passwordController.text;
>>>>>>> Stashed changes

    String? error;

<<<<<<< Updated upstream
    if (name.isEmpty) {
      error = 'Please enter your full name';
    } else if (!RegExp(
      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
    ).hasMatch(email)) {
      error = 'Please enter a valid email';
    } else if (!RegExp(
      r'^\+?[0-9]{10,15}$',
    ).hasMatch(phone.replaceAll(RegExp(r'[\s-]'), ''))) {
      error = 'Please enter a valid phone number';
    } else if (password.length < 8) {
      error = 'Password must contain at least 8 characters';
    } else if (!RegExp(r'[0-9]').hasMatch(password)) {
      error = 'Password must contain at least one number';
    } else if (!agreeToTerms) {
      error = 'Please accept Terms & Conditions';
=======
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      showMessage('Please enter a valid email', false);
      return;
>>>>>>> Stashed changes
    }

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
      return;
    }

<<<<<<< Updated upstream
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Signup form validated successfully!'),
=======
    if (!acceptTerms) {
      showMessage(
        'Please accept the Terms and Conditions',
        false,
      );
      return;
    }

    if (isSubmitting) return;

    setState(() {
      isSubmitting = true;
    });

    try {
      // STEP 1: REGISTER
      final success = await authController.register(
        fullName: name,
        email: email,
        phone: phone,
        password: password,
        role: widget.role,
      );

      if (!mounted) return;

      if (!success) {
        showMessage(
          authController.errorMessage.value,
          false,
        );
        return;
      }

      print('REGISTER SUCCESS');

      // STEP 2: FETCH AUTHENTICATED PROFILE
      final profileLoaded = await authController.getProfile();

      if (!mounted) return;

      if (!profileLoaded) {
        showMessage(
          'Account created, but profile could not be loaded: '
              '${authController.errorMessage.value}. '
              'Please log in to try again.',
          false,
        );
        return;
      }

      // STEP 3: CHECK ROLE FROM BACKEND
      final role = authController.userProfile['role']
          ?.toString()
          .trim()
          .toLowerCase() ??
          '';

      print('REGISTERED USER ROLE: $role');

      Widget destination;

      if (role == 'teacher') {
        destination = const TeacherMainScreen();
      } else if (role == 'student') {
        destination = const StudentMainScreen();
      } else {
        showMessage(
          'Unsupported account role: $role',
          false,
        );
        return;
      }

      // STEP 4: NAVIGATE TO CORRECT MODULE
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => destination,
        ),
            (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      print('SIGNUP FLOW ERROR: $e');

      showMessage(
        'Signup error: $e',
        false,
      );
    } finally {
      if (mounted) {
        setState(() {
          isSubmitting = false;
        });
      }
    }
  }

  // SNACKBAR
  void showMessage(String message, bool success) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: success ? Colors.green : Colors.red,
        duration: const Duration(seconds: 5),
>>>>>>> Stashed changes
      ),
    );
  }

<<<<<<< Updated upstream
=======
  // CUSTOM INPUT
  Widget buildInput({
    required String label,
    required String hint,
    required TextEditingController controller,
    required IconData icon,
    bool password = false,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 8),

        TextField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: password && isObscure,
          decoration: InputDecoration(
            hintText: hint,

            prefixIcon: Icon(
              icon,
              color: AppColors.textSecondary,
            ),

            suffixIcon: password
                ? InkWell(
              onTap: () {
                setState(() {
                  isObscure = !isObscure;
                });
              },
              child: Icon(
                isObscure
                    ? Icons.visibility_off
                    : Icons.visibility,
              ),
            )
                : null,

            filled: true,
            fillColor: Colors.white,

            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 15,
            ),

            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),

            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.border,
              ),
            ),

            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.primary,
              ),
            ),
          ),
        ),

        const SizedBox(height: 17),
      ],
    );
  }

>>>>>>> Stashed changes
  @override
  void dispose() {
    passwordController.removeListener(updatePasswordStrength);

    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior:
          ScrollViewKeyboardDismissBehavior.onDrag,

          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 20,
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
<<<<<<< Updated upstream
                // Back button and role badge
=======
                // TOP BAR
>>>>>>> Stashed changes
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        height: 35,
                        width: 35,
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_new,
                          size: 16,
                        ),
                      ),
                    ),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xffEEF2FF),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        widget.role,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                const Text(
                  'Create your account',
                  style: TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                    color: AppColors.dark,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'It takes less than a minute.',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),

                const SizedBox(height: 25),

                // Full name
                CustomTextField(
                  label: 'Full name',
                  hintText: 'Enter your full name',
                  controller: nameController,
                  prefixIcon: const Icon(
                    Icons.person_outline,
                    size: 20,
                  ),
                ),

                const SizedBox(height: 16),

                // Email
                CustomTextField(
                  label: 'Email',
                  hintText: 'Enter your email',
                  controller: emailController,
                  prefixIcon: Padding(
                    padding: const EdgeInsets.all(13),
                    child: Image.asset(
                      AppAssets.email,
                      width: 18,
                      height: 18,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Phone
                CustomTextField(
                  label: 'Phone',
                  hintText: '+92 300 1234567',
                  controller: phoneController,
                  prefixIcon: Padding(
                    padding: const EdgeInsets.all(13),
                    child: Image.asset(
                      AppAssets.phone,
                      width: 18,
                      height: 18,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Password
                CustomTextField(
                  label: 'Password',
                  hintText: 'Create a password',
                  controller: passwordController,
                  obscureText: isObscure,
                  prefixIcon: Padding(
                    padding: const EdgeInsets.all(13),
                    child: Image.asset(
                      AppAssets.lock,
                      width: 18,
                      height: 18,
                    ),
                  ),
                  suffixIcon: InkWell(
                    onTap: () {
                      setState(() {
                        isObscure = !isObscure;
                      });
                    },
                    child: Padding(padding: const EdgeInsets.all(13),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Image.asset(AppAssets.eye,
                          width: 20,
                          height: 20,
                          ),
                          if (isObscure)
                            Transform.rotate(angle: -0.7,
                            child: Container(
                              height: 2,
                              width: 24,
                              color: AppColors.textSecondary,
                            ),
                            ),
                        ],
                      ),

                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Password strength bars
                Row(
                  children: [
                    for (int index = 0; index < 4; index++)
                      Expanded(
                        child: Container(
                          margin: const EdgeInsets.only(right: 5),
                          height: 4,
                          decoration: BoxDecoration(
                            color: index < passwordStrength
                                ? AppColors.success
                                : AppColors.border,
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                      ),

                    const SizedBox(width: 10),

                    Text(
                      strengthText,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                const Text(
                  'Use 8+ characters, a number and a capital letter.',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),

                const SizedBox(height: 20),

                // Terms checkbox
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: () {
                        setState(() {
                          agreeToTerms = !agreeToTerms;
                        });
                      },
                      child: Icon(
                        agreeToTerms
                            ? Icons.check_box
                            : Icons.check_box_outline_blank,
                        color: AppColors.primary,
                        size: 20,
                      ),
                    ),

                    const SizedBox(width: 8),

                    const Expanded(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'I agree to the ',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            TextSpan(
                              text: 'Terms of Service',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            TextSpan(text: ' and '),
                            TextSpan(
                              text: 'Privacy Policy',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 22),

<<<<<<< Updated upstream
                // Create account
                CustomButton(
                  title: 'Create account',
                  onTap: validateSignup,
                ),

                const SizedBox(height: 18),

                const Center(
                  child: Text(
                    'or',
                    style: TextStyle(
                      color: AppColors.textSecondary,
=======
                // CREATE ACCOUNT BUTTON
                Obx(() {
                  final loading = isSubmitting ||
                      authController.isLoading.value ||
                      authController.isProfileLoading.value;

                  return InkWell(
                    onTap: loading ? null : validateSignup,

                    child: Container(
                      width: double.infinity,
                      height: 50,
                      alignment: Alignment.center,

                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),

                      child: loading
                          ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                          : const Text(
                        'Create Account',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
>>>>>>> Stashed changes
                    ),
                  ),
                ),

                const SizedBox(height: 18),

<<<<<<< Updated upstream
                // Google signup
                InkWell(
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Google signup will be integrated later',
                        ),
                      ),
                    );
                  },
                  child: Container(
                    height: 48,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      border: Border.all(
                        color: AppColors.border,
=======
                // LOGIN NAVIGATION
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Already have an account?',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),

                      TextButton(
                        onPressed: isSubmitting
                            ? null
                            : () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => LoginScreen(
                                role: widget.role,
                              ),
                            ),
                          );
                        },

                        child: const Text(
                          'Log in',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
>>>>>>> Stashed changes
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          AppAssets.google,
                          width: 20,
                          height: 20,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Sign up with Google',
                          style: TextStyle(fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                // Login navigation
                Center(
                  child: InkWell(
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => LoginScreen(
                            role: widget.role,
                          ),
                        ),
                      );
                    },
                    child: const Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: 'Already have an account? ',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          TextSpan(
                            text: 'Log in',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
