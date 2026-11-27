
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
import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
>>>>>>> Stashed changes

import 'signup_screen.dart';
import 'forgot_password_screen.dart';

class LoginScreen extends StatefulWidget {
  final String role;

  const LoginScreen({
    super.key,
    this.role = 'Student',
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool rememberMe = true;
  bool isObscure = true;
<<<<<<< Updated upstream
  // Login validation
  void validateLogin() {
    String email = emailController.text.trim();
    String password = passwordController.text;
=======
  bool isSubmitting = false;

  // LOGIN VALIDATION + API + ROLE NAVIGATION
  Future<void> validateLogin() async {
    final email = emailController.text.trim();
    final password = passwordController.text;
>>>>>>> Stashed changes

    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      showMessage('Please enter a valid email', false);
      return;
    }

    if (password.isEmpty) {
      showMessage('Please enter your password', false);
      return;
    }

<<<<<<< Updated upstream
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Login form validated successfully!'),
=======
    if (isSubmitting) return;

    setState(() {
      isSubmitting = true;
    });

    try {
      // STEP 1: LOGIN API
      final success = await authController.login(
        email: email,
        password: password,
      );

      if (!mounted) return;

      if (!success) {
        showMessage(
          authController.errorMessage.value,
          false,
        );
        return;
      }

      print('LOGIN SUCCESS');

      // STEP 2: GET AUTHENTICATED USER PROFILE
      final profileLoaded = await authController.getProfile();

      if (!mounted) return;

      if (!profileLoaded) {
        showMessage(
          'Login successful, but profile failed: '
              '${authController.errorMessage.value}',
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

      print('LOGGED IN USER ROLE: $role');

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

      print('LOGIN FLOW ERROR: $e');
      showMessage('Login error: $e', false);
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

  @override
  void dispose() {
    emailController.dispose();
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
                // TOP BAR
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

                const SizedBox(height: 32),

                // LOGO
                Image.asset(
                  AppAssets.logo,
                  height: 38,
                  width: 38,
                ),

                const SizedBox(height: 18),

                const Text(
                  'Welcome back',
                  style: TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                    color: AppColors.dark,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Log in to continue learning.',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),

                const SizedBox(height: 25),

                // EMAIL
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

                // PASSWORD
                CustomTextField(
                  label: 'Password',
                  hintText: 'Enter your password',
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
                    child: Padding(
                      padding: const EdgeInsets.all(13),
                      child: Stack(
                        alignment: Alignment.center,
<<<<<<< Updated upstream
                      children: [
                        Image.asset(
                          AppAssets.eye,
                          width: 20,
                          height: 20,
                        ),

                        if (isObscure)
                          Transform.rotate(
                            angle: -0.7,
                            child: Container(
                              height: 2,
                              width: 24,
                              color: AppColors.textSecondary,
=======
                        children: [
                          Image.asset(
                            AppAssets.eye,
                            width: 20,
                            height: 20,
                          ),
                          if (isObscure)
                            Transform.rotate(
                              angle: -0.7,
                              child: Container(
                                height: 2,
                                width: 24,
                                color: AppColors.textSecondary,
                              ),
>>>>>>> Stashed changes
                            ),
                          ),
                      ],
                  ),
                  ),
                ),
                ),
                const SizedBox(height: 16),

                // REMEMBER ME + FORGOT PASSWORD
                Row(
                  children: [
                    InkWell(
                      onTap: () {
                        setState(() {
                          rememberMe = !rememberMe;
                        });
                      },
                      child: Icon(
                        rememberMe
                            ? Icons.check_box
                            : Icons.check_box_outline_blank,
                        color: AppColors.primary,
                        size: 20,
                      ),
                    ),

                    const SizedBox(width: 6),

                    const Text(
                      'Remember me',
                      style: TextStyle(fontSize: 12),
                    ),

                    const Spacer(),

                    TextButton(
                      onPressed: () {
<<<<<<< Updated upstream
                        ForgotPasswordScreen.showForgotPassword(
                          context,
                        );
=======
                        ForgotPasswordScreen.showForgotPassword(context);
>>>>>>> Stashed changes
                      },
                      child: const Text(
                        'Forgot password?',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

<<<<<<< Updated upstream
                // Login button
                CustomButton(
                  title: 'Log in',
                  onTap: validateLogin,
                ),
=======
                // LOGIN BUTTON
                Obx(() {
                  final loading = isSubmitting ||
                      authController.isLoading.value ||
                      authController.isProfileLoading.value;

                  if (loading) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(12),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }

                  return CustomButton(
                    title: 'Log in',
                    onTap: validateLogin,
                  );
                }),
>>>>>>> Stashed changes

                const SizedBox(height: 20),

                const Center(
                  child: Text(
                    'or',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

<<<<<<< Updated upstream
                // Google login
=======
                // GOOGLE LOGIN
>>>>>>> Stashed changes
                InkWell(
                  onTap: () {
                    showMessage(
                      'Google login will be integrated later',
                      false,
                    );
                  },
                  child: Container(
                    width: double.infinity,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      border: Border.all(
                        color: AppColors.border,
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
                          'Continue with Google',
                          style: TextStyle(fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 70),

                // SIGNUP NAVIGATION
                Center(
                  child: InkWell(
                    onTap: isSubmitting
                        ? null
                        : () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => SignupScreen(
                            role: widget.role,
                          ),
                        ),
                      );
                    },
                    child: const Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: 'New to Learnova? ',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          TextSpan(
                            text: 'Sign up',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 25),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
