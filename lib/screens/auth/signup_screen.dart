import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/motion/haptics.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/state/auth_providers.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/widgets/otlob_snack.dart';
import 'package:otlob_app/widgets/app_text_field.dart';
import 'package:otlob_app/design_system/glyphs/git_mark.dart';
import 'package:otlob_app/widgets/auth_bits.dart';
import 'package:otlob_app/widgets/primary_button.dart';
import 'package:otlob_app/widgets/staggered_column.dart';

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _password = TextEditingController();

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
    final auth = ref.watch(authProvider);
    if (auth == null) {
      context.go(AppRoutes.home);
      return;
    }
    final ok = await auth.signUpWithEmail(
      name: _name.text,
      email: _email.text,
      password: _password.text,
      phone: _phone.text,
    );
    if (!mounted) {
      return;
    }
    if (ok) {
      context.go(AppRoutes.home);
    } else {
      Haptics.failed();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(auth.error ?? 'The account could not be created.'),
          ),
        );
    }
  }

  void _notice(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(OtlobSnack.message(message));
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
                Text(
                  'Create an account',
                  style: AppTextStyles.display.copyWith(fontSize: 26),
                ),
                const SizedBox(height: 7),
                Text(
                  'Connect with your friends today!',
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.mutedBlue,
                  ),
                ),
                const SizedBox(height: 24),
                AppTextField(
                  label: 'Name',
                  hint: 'Enter your name',
                  controller: _name,
                  textInputAction: TextInputAction.next,
                  validator: (value) =>
                      (value ?? '').trim().isEmpty ? 'Enter your name' : null,
                ),
                const SizedBox(height: 18),
                AppTextField(
                  label: 'Email address',
                  hint: 'Enter your email',
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    final text = value?.trim() ?? '';
                    if (!text.contains('@') || !text.contains('.')) {
                      return 'Enter a valid email address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),
                AppTextField(
                  label: 'Phone number',
                  hint: 'Enter your phone',
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  validator: (value) => (value ?? '').trim().length < 8
                      ? 'Enter your phone number'
                      : null,
                ),
                const SizedBox(height: 18),
                AppTextField(
                  label: 'Password',
                  hint: 'Enter your password',
                  controller: _password,
                  obscure: true,
                  textInputAction: TextInputAction.done,
                  validator: (value) => (value ?? '').length < 6
                      ? 'Password must be at least 6 characters'
                      : null,
                ),
                const SizedBox(height: 19),
                // Nothing to remember and nothing to recover on a form that
                // creates the account. Row 146.
                const SizedBox(height: 29),
                PrimaryButton(
                  label: 'Sign up',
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
                      icon: const GitMark(),
                      onPressed: () => _notice(
                        'Sign-in is not connected yet. Check the connection and try again.',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                AuthLink(
                  prompt: 'Already have an account? ',
                  actionLabel: 'Log in',
                  onPressed: () => context.pushReplacement(AppRoutes.login),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
