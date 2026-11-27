
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../presentation/widgets/custom_button.dart';

// Controls the three bottom sheets
class ForgotPasswordScreen {
  static Future<void> showForgotPassword(BuildContext context) async {
    final email = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(25),
        ),
      ),
      builder: (context) => const _EmailSheet(),
    );

    if (!context.mounted || email == null) return;

    await showOtpSheet(context, email);
  }

  static Future<void> showOtpSheet(
      BuildContext context,
      String email,
      ) async {
    final verified = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(25),
        ),
      ),
      builder: (context) => _OtpSheet(email: email),
    );

    if (!context.mounted || verified != true) return;

    await showResetPasswordSheet(context);
  }

  static Future<void> showResetPasswordSheet(
      BuildContext context,
      ) async {
    final completed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(25),
        ),
      ),
      builder: (context) => const _ResetPasswordSheet(),
    );

    if (!context.mounted || completed != true) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Password reset demo completed!'),
      ),
    );
  }
}

// Common top drag indicator
class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: AppColors.border,
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}

// FIRST SHEET - EMAIL
class _EmailSheet extends StatefulWidget {
  const _EmailSheet();

  @override
  State<_EmailSheet> createState() => _EmailSheetState();
}

class _EmailSheetState extends State<_EmailSheet> {
  final emailController = TextEditingController();

  void sendCode() {
    final email = emailController.text.trim();

    if (!RegExp(
      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
    ).hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid email'),
        ),
      );
      return;
    }

    // Return email to open OTP bottom sheet
    Navigator.pop(context, email);
  }

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 15,
        bottom: MediaQuery.of(context).viewInsets.bottom + 25,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SheetHandle(),

            const SizedBox(height: 25),

            const Text(
              'Forgot password?',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: AppColors.dark,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              "Enter your email and we'll send you a 4-digit code.",
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),

            const SizedBox(height: 22),

            const Text('Email'),

            const SizedBox(height: 8),

            TextFormField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                hintText: 'Enter your email',
                prefixIcon: Padding(
                  padding: const EdgeInsets.all(13),
                  child: Image.asset(
                    AppAssets.email,
                    width: 18,
                    height: 18,
                  ),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 20),

            CustomButton(
              title: 'Send code',
              onTap: sendCode,
            ),

            const SizedBox(height: 15),

            Center(
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Back to login'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// SECOND SHEET - OTP
class _OtpSheet extends StatefulWidget {
  final String email;

  const _OtpSheet({required this.email});

  @override
  State<_OtpSheet> createState() => _OtpSheetState();
}

class _OtpSheetState extends State<_OtpSheet> {
  final List<TextEditingController> otpControllers =
  List.generate(4, (_) => TextEditingController());

  final List<FocusNode> focusNodes =
  List.generate(4, (_) => FocusNode());

  Timer? timer;
  int secondsRemaining = 60;

  @override
  void initState() {
    super.initState();
    startTimer();
  }

  void startTimer() {
    timer?.cancel();

    setState(() {
      secondsRemaining = 60;
    });

    timer = Timer.periodic(
      const Duration(seconds: 1),
          (timer) {
        if (secondsRemaining > 0) {
          setState(() {
            secondsRemaining--;
          });
        } else {
          timer.cancel();
        }
      },
    );
  }

  void onOtpChanged(String value, int index) {
    if (value.isNotEmpty && index < 3) {
      focusNodes[index + 1].requestFocus();
    }

    if (value.isEmpty && index > 0) {
      focusNodes[index - 1].requestFocus();
    }

    if (value.isNotEmpty && index == 3) {
      FocusScope.of(context).unfocus();
    }
  }

  void verifyOtp() {
    final otp = otpControllers
        .map((controller) => controller.text)
        .join();

    if (!RegExp(r'^\d{4}$').hasMatch(otp)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid 4-digit OTP'),
        ),
      );
      return;
    }

    // UI demo only: real OTP verification needs an API
    Navigator.pop(context, true);
  }

  void resendCode() {
    if (secondsRemaining > 0) return;

    for (final controller in otpControllers) {
      controller.clear();
    }

    focusNodes[0].requestFocus();

    startTimer();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Resend demo: no real code was sent'),
      ),
    );
  }

  @override
  void dispose() {
    timer?.cancel();

    for (final controller in otpControllers) {
      controller.dispose();
    }

    for (final node in focusNodes) {
      node.dispose();
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 15,
        bottom: MediaQuery.of(context).viewInsets.bottom + 25,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SheetHandle(),

            const SizedBox(height: 25),

            const Text(
              'Verify your email',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: AppColors.dark,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Enter the 4-digit code sent to ${widget.email}',
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),

            const SizedBox(height: 25),

            // Four separate OTP boxes
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(4, (index) {
                return SizedBox(
                  width: 58,
                  height: 60,
                  child: TextFormField(
                    controller: otpControllers[index],
                    focusNode: focusNodes[index],
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    textInputAction: index == 3
                        ? TextInputAction.done
                        : TextInputAction.next,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.dark,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(1),
                    ],
                    onChanged: (value) {
                      onOtpChanged(value, index);
                    },
                    decoration: InputDecoration(
                      counterText: '',
                      filled: true,
                      fillColor: AppColors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 15,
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
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),

            const SizedBox(height: 22),

            Center(
              child: Column(
                children: [
                  const Text(
                    "Didn't receive the code?",
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),

                  const SizedBox(height: 5),

                  TextButton(
                    onPressed: secondsRemaining == 0
                        ? resendCode
                        : null,
                    child: Text(
                      secondsRemaining == 0
                          ? 'Resend code'
                          : 'Resend code in ${secondsRemaining}s',
                      style: TextStyle(
                        color: secondsRemaining == 0
                            ? AppColors.primary
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            CustomButton(
              title: 'Verify code',
              onTap: verifyOtp,
            ),

            const SizedBox(height: 15),

            Center(
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Back to login'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// THIRD SHEET - RESET PASSWORD
class _ResetPasswordSheet extends StatefulWidget {
  const _ResetPasswordSheet();

  @override
  State<_ResetPasswordSheet> createState() =>
      _ResetPasswordSheetState();
}

class _ResetPasswordSheetState extends State<_ResetPasswordSheet> {
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool isObscure = true;
  bool isConfirmObscure = true;

  Widget passwordEye({
    required bool obscure,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Image.asset(
              AppAssets.eye,
              width: 20,
              height: 20,
            ),
            if (obscure)
              Transform.rotate(
                angle: -0.7,
                child: Container(
                  width: 24,
                  height: 2,
                  color: AppColors.textSecondary,
                ),
              ),
          ],
        ),
      ),
    );
  }

  void savePassword() {
    final password = passwordController.text;
    final confirmPassword = confirmPasswordController.text;

    if (password.length < 8 ||
        !RegExp(r'[0-9]').hasMatch(password)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Password needs 8 characters and a number',
          ),
        ),
      );
      return;
    }

    if (password != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Passwords do not match'),
        ),
      );
      return;
    }

    // UI demo only: no backend password update
    Navigator.pop(context, true);
  }

  @override
  void dispose() {
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 15,
        bottom: MediaQuery.of(context).viewInsets.bottom + 25,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SheetHandle(),

            const SizedBox(height: 25),

            const Text(
              'Create new password',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: AppColors.dark,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Choose something you have not used before.',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),

            const SizedBox(height: 22),

            const Text('New password'),

            const SizedBox(height: 8),

            TextFormField(
              controller: passwordController,
              obscureText: isObscure,
              decoration: InputDecoration(
                hintText: 'Enter new password',
                prefixIcon: Padding(
                  padding: const EdgeInsets.all(13),
                  child: Image.asset(
                    AppAssets.lock,
                    width: 18,
                    height: 18,
                  ),
                ),
                suffixIcon: passwordEye(
                  obscure: isObscure,
                  onTap: () {
                    setState(() {
                      isObscure = !isObscure;
                    });
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 15),

            const Text('Confirm password'),

            const SizedBox(height: 8),

            TextFormField(
              controller: confirmPasswordController,
              obscureText: isConfirmObscure,
              decoration: InputDecoration(
                hintText: 'Confirm password',
                prefixIcon: Padding(
                  padding: const EdgeInsets.all(13),
                  child: Image.asset(
                    AppAssets.lock,
                    width: 18,
                    height: 18,
                  ),
                ),
                suffixIcon: passwordEye(
                  obscure: isConfirmObscure,
                  onTap: () {
                    setState(() {
                      isConfirmObscure = !isConfirmObscure;
                    });
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 20),

            CustomButton(
              title: 'Save password',
              onTap: savePassword,
            ),
          ],
        ),
      ),
    );
  }
}
