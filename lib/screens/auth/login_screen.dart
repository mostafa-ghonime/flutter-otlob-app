import 'package:flutter/material.dart';

import '../../data/catalog.dart';
import '../../services/auth_service.dart';
import '../../routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/auth_bits.dart';
import '../../widgets/primary_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController(text: Catalog.userEmail);
  final TextEditingController _password = TextEditingController(text: 'password123');
  bool _rememberMe = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() != true) {
      return;
    }
    Navigator.of(context).pushReplacementNamed(AppRoutes.home);
  }

  Future<void> _signInWithGitHub() async {
    final AuthService? auth = AuthScope.maybeOf(context);
    if (auth == null) {
      _comingSoon('GitHub sign in');
      return;
    }
    final bool ok = await auth.signInWithGitHub();
    if (!mounted) {
      return;
    }
    if (ok) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.home);
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(auth.error ?? 'GitHub sign-in failed.')));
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
                Text('Hi, Wecome Back! 👋', style: AppTextStyles.display.copyWith(fontSize: 26)),
                const SizedBox(height: 6),
                Text(
                  "Hello again, you've been missed!",
                  style: AppTextStyles.body.copyWith(color: AppColors.mutedBlue),
                ),
                const SizedBox(height: 26),
                AppTextField(
                  label: 'Email',
                  hint: 'sophat.leat@nintrea.live',
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  validator: (String? value) {
                    final String text = value?.trim() ?? '';
                    if (text.isEmpty) {
                      return 'Enter your email address';
                    }
                    if (!text.contains('@') || !text.contains('.')) {
                      return 'Enter a valid email address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Password',
                  hint: 'Please Enter Your Password',
                  controller: _password,
                  obscure: true,
                  textInputAction: TextInputAction.done,
                  validator: (String? value) {
                    if ((value ?? '').length < 6) {
                      return 'Password must be at least 6 characters';
                    }
                    return null;
                  },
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
                PrimaryButton(label: 'Login', onPressed: _submit),
                const SizedBox(height: 22),
                const OrDivider(),
                const SizedBox(height: 18),
                Row(
                  children: <Widget>[
                    SocialButton(
                      label: 'GitHub',
                      icon: Icons.code_rounded,
                      onPressed: _signInWithGitHub,
                    ),
                    const SizedBox(width: 12),
                    SocialButton(
                      label: 'GitLab',
                      icon: Icons.change_history_rounded,
                      onPressed: () => _comingSoon('GitLab sign in'),
                    ),
                  ],
                ),
                const SizedBox(height: 26),
                AuthLink(
                  prompt: "Don't have an account ? ",
                  actionLabel: 'Sign Up',
                  onPressed: () => Navigator.of(context).pushReplacementNamed(AppRoutes.signup),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
