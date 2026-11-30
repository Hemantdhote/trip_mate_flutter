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
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final AuthController _authController = Get.find<AuthController>();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submitSignup() async {
    if (!_formKey.currentState!.validate()) return;
    final success = await _authController.signup(
      name: _nameController.text,
      email: _emailController.text,
      password: _passwordController.text,
    );
    if (!mounted) return;
    if (success) {
      Get.offAllNamed(AppRoutes.mainNav);
    }
  }

  Future<void> _submitGoogleLogin() async {
    final success = await _authController.loginWithGoogle();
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
            key: _formKey,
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
                  controller: _nameController,
                  validator: (value) =>
                      Validators.validateRequired(value, 'your full name'),
                ),
                const SizedBox(height: 18),
                CustomTextField(
                  label: 'Email address',
                  hint: 'Enter email address',
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.validateEmail,
                ),
                const SizedBox(height: 18),
                Obx(
                  () => CustomTextField(
                    label: 'Password',
                    hint: 'Enter password',
                    controller: _passwordController,
                    obscureText: _authController.obscurePassword.value,
                    validator: Validators.validatePassword,
                    suffixIcon: IconButton(
                      onPressed: _authController.togglePasswordVisibility,
                      icon: Icon(
                        _authController.obscurePassword.value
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
                    isLoading: _authController.isLoading.value,
                    onPressed: _submitSignup,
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
                    onPressed: _authController.isLoading.value
                        ? null
                        : _submitGoogleLogin,
                  ),
                ),
                const SizedBox(height: 28),
                Center(
                  child: GestureDetector(
                    onTap: () {
                      if (Get.key.currentState?.canPop() ?? false) {
                        Get.back();
                      } else {
                        Get.offAllNamed(AppRoutes.login);
                      }
                    },
                    child: RichText(
                      text: TextSpan(
                        text: 'Already have an account? ',
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        children: [
                          TextSpan(
                            text: 'Log in',
                            style: textTheme.bodyMedium?.copyWith(
                              color: AppColors.primaryAction,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
