import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/auth_bits.dart';
import '../../widgets/primary_button.dart';
import '../../motion/haptics.dart';
import '../../widgets/staggered_column.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  bool _rememberMe = true;

  @override
  void dispose() {
    _email.dispose();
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
    final bool ok = await auth.signInWithEmail(
      email: _email.text,
      password: _password.text,
    );
    if (!mounted) {
      return;
    }
    if (ok) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.home);
    } else {
      Haptics.failed();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(auth.error ?? 'Sign in did not complete.')));
    }
  }

  Future<void> _signInWithGitHub() async {
    final AuthService? auth = AuthScope.maybeOf(context);
    if (auth == null) {
      _notice('Sign-in is not connected yet. Check the connection and try again.');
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

  /// Sends the reset mail to the address typed above.
  ///
  /// The frame draws the link inside the remember row, so there is no second
  /// field to fill: the address is the one in the email field, and the answer
  /// is a line at the bottom of the screen either way.
  Future<void> _sendReset() async {
    final AuthService? auth = AuthScope.maybeOf(context);
    final String email = _email.text.trim();
    if (email.isEmpty || !email.contains('@') || !email.contains('.')) {
      _notice('Type the email you signed up with, then tap Forgot password.');
      return;
    }
    if (auth == null) {
      _comingSoon('Password reset');
      return;
    }
    final String? failure = await auth.sendPasswordReset(email);
    if (!mounted) {
      return;
    }
    if (failure == null) {
      _notice('Reset link sent to $email. Check that inbox.');
    } else {
      Haptics.failed();
      _notice(failure);
    }
  }

  void _notice(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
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
            child: StaggeredColumn(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text('Hi, Welcome Back! 👋', style: AppTextStyles.display.copyWith(fontSize: 26)),
                const SizedBox(height: 7),
                Text(
                  "Hello again, you've been missed!",
                  style: AppTextStyles.body.copyWith(color: AppColors.mutedBlue),
                ),
                const SizedBox(height: 58),
                AppTextField(
                  label: 'Email',
                  // No invented address: the label above the field says Email.
                  hint: '',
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
                const SizedBox(height: 18),
                AppTextField(
                  label: 'Password',
                  hint: 'Enter your password',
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
                        'Remember me',
                        style: AppTextStyles.meta,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    TextButton(
                      onPressed: _sendReset,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 32),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'Forgot password',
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
                  label: 'Log in',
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
                      onPressed: _signInWithGitHub,
                    ),
                    const SizedBox(width: 12),
                    SocialButton(
                      label: 'GitLab',
                      iconAsset: 'assets/icons/gitlab.svg',
                      iconColor: const Color(0xFFFC6D26),
                      onPressed: () {},
                    ),
                  ],
                ),
                const SizedBox(height: 26),
                AuthLink(
                  prompt: "Don't have an account? ",
                  actionLabel: 'Sign up',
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
