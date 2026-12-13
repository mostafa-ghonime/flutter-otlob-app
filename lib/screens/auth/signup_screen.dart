import 'package:flutter/material.dart';

import '../../routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/auth_bits.dart';
import '../../widgets/primary_button.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _password = TextEditingController();
  bool _rememberMe = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() != true) {
      return;
    }
    Navigator.of(context).pushReplacementNamed(AppRoutes.home);
  }

  void _comingSoon(String label) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$label is not part of this build.')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 26, 24, 26),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text('Create an account', style: AppTextStyles.display.copyWith(fontSize: 26)),
                const SizedBox(height: 6),
                Text(
                  'Connect with your friends today!',
                  style: AppTextStyles.body.copyWith(color: AppColors.mutedBlue),
                ),
                const SizedBox(height: 24),
                AppTextField(
                  label: 'Name',
                  hint: 'Enter your name',
                  controller: _name,
                  textInputAction: TextInputAction.next,
                  validator: (String? value) =>
                      (value ?? '').trim().isEmpty ? 'Enter your name' : null,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: 'Email Address',
                  hint: 'Enter your email',
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  validator: (String? value) {
                    final String text = value?.trim() ?? '';
                    if (!text.contains('@') || !text.contains('.')) {
                      return 'Enter a valid email address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: 'Phone Number',
                  hint: 'Enter your phone',
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  validator: (String? value) =>
                      (value ?? '').trim().length < 8 ? 'Enter your phone number' : null,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: 'Password',
                  hint: 'Please Enter Your Password',
                  controller: _password,
                  obscure: true,
                  textInputAction: TextInputAction.done,
                  validator: (String? value) => (value ?? '').length < 6
                      ? 'Password must be at least 6 characters'
                      : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Checkbox(
                      value: _rememberMe,
                      onChanged: (bool? value) => setState(() => _rememberMe = value ?? false),
                      visualDensity: VisualDensity.compact,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        'Remember Me',
                        style: AppTextStyles.meta,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    TextButton(
                      onPressed: () => _comingSoon('Password reset'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 32),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'Forgot Password',
                        style: AppTextStyles.meta.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                PrimaryButton(label: 'Sign Up', onPressed: _submit),
                const SizedBox(height: 22),
                const OrDivider(),
                const SizedBox(height: 18),
                Row(
                  children: <Widget>[
                    SocialButton(
                      label: 'GitHub',
                      iconAsset: 'assets/icons/github.svg',
                      onPressed: () => _comingSoon('GitHub sign in'),
                    ),
                    const SizedBox(width: 12),
                    SocialButton(
                      label: 'GitLab',
                      iconAsset: 'assets/icons/gitlab.svg',
                      onPressed: () => _comingSoon('GitLab sign in'),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                AuthLink(
                  prompt: 'Already have an account ? ',
                  actionLabel: 'Login',
                  onPressed: () => Navigator.of(context).pushReplacementNamed(AppRoutes.login),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
