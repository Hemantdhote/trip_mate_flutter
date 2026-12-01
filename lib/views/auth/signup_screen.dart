import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/app_routes.dart';
import '../../constants/app_constants.dart';
import '../../controllers/auth_controller.dart';
import '../../theme/app_colors.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import 'widgets/auth_header.dart';
import 'widgets/social_login_button.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final AuthController authController = Get.find<AuthController>();

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> submitSignup() async {
    if (!formKey.currentState!.validate()) return;

    bool success = await authController.signup(
      name: nameController.text,
      email: emailController.text,
      password: passwordController.text,
    );

    if (!mounted) return;
    if (success) {
      Get.offAllNamed(AppRoutes.mainNav);
    }
  }

  Future<void> submitGoogleLogin() async {
    bool success = await authController.loginWithGoogle();
    if (!mounted) return;
    if (success) {
      Get.offAllNamed(AppRoutes.mainNav);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                const AuthHeader(
                  title: AppConstants.signupTitle,
                  subtitle: AppConstants.signupSubtitle,
                ),
                const SizedBox(height: 32),
                CustomTextField(
                  label: 'Full name',
                  hint: 'Enter full name',
                  controller: nameController,
                  validator: (value) =>
                      Validators.validateRequired(value, 'your full name'),
                ),
                const SizedBox(height: 18),
                CustomTextField(
                  label: 'Email address',
                  hint: 'Enter email address',
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.validateEmail,
                ),
                const SizedBox(height: 18),
                Obx(
                  () => CustomTextField(
                    label: 'Password',
                    hint: 'Enter password',
                    controller: passwordController,
                    obscureText: authController.obscurePassword.value,
                    validator: Validators.validatePassword,
                    suffixIcon: IconButton(
                      onPressed: authController.togglePasswordVisibility,
                      icon: Icon(
                        authController.obscurePassword.value
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: AppColors.textMuted,
                        size: 20,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                Obx(
                  () => CustomButton(
                    text: 'Create account',
                    isLoading: authController.isLoading.value,
                    onPressed: submitSignup,
                  ),
                ),
                const SizedBox(height: 24),
                Center(
                  child: Text(
                    'or continue with',
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Obx(
                  () => SocialLoginButton(
                    onPressed: authController.isLoading.value
                        ? null
                        : submitGoogleLogin,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Already have an account? ',
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        if (Get.key.currentState?.canPop() ?? false) {
                          Get.back();
                        } else {
                          Get.offAllNamed(AppRoutes.login);
                        }
                      },
                      child: Text(
                        'Log in',
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.primaryAction,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
