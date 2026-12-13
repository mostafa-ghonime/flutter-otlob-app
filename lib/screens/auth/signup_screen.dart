import 'package:flutter/material.dart';

import '../../routes.dart';
import '../../services/auth_service.dart';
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

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() != true) {
      return;
    }
    final AuthService? auth = AuthScope.maybeOf(context);
    if (auth == null) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.home);
      return;
    }
    final bool ok = await auth.signUpWithEmail(
      name: _name.text,
      email: _email.text,
      password: _password.text,
      phone: _phone.text,
    );
    if (!mounted) {
      return;
    }
    if (ok) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.home);
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(auth.error ?? 'The account could not be created.')));
    }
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
                const SizedBox(height: 7),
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
                const SizedBox(height: 18),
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
                const SizedBox(height: 18),
                AppTextField(
                  label: 'Phone Number',
                  hint: 'Enter your phone',
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  validator: (String? value) =>
                      (value ?? '').trim().length < 8 ? 'Enter your phone number' : null,
                ),
                const SizedBox(height: 18),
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
                const SizedBox(height: 19),
                Row(
                  children: <Widget>[
                    GestureDetector(
                      onTap: () => setState(() => _rememberMe = !_rememberMe),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(
                            color: _rememberMe ? AppColors.ink : AppColors.line,
                            width: 1.4,
                          ),
                        ),
                        child: _rememberMe
                            ? const Icon(Icons.check_rounded, size: 16, color: AppColors.ink)
                            : null,
                      ),
                    ),
                    const SizedBox(width: 9),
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
                const SizedBox(height: 29),
                PrimaryButton(
                  label: 'Sign Up',
                  onPressed: _submit,
                  radius: 8,
                  height: 49,
                  shadow: false,
                ),
                const SizedBox(height: 32),
                const OrDivider(),
                const SizedBox(height: 27),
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
                      iconColor: const Color(0xFFFC6D26),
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
