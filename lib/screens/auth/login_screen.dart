import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/data/api/api_exception.dart';
import 'package:otlob_app/data/api/error_copy.dart';
import 'package:otlob_app/data/brand_copy.dart';
import 'package:otlob_app/design_system/brand/logo.dart';
import 'package:otlob_app/design_system/components/focus_ring.dart';
import 'package:otlob_app/design_system/glyphs/git_mark.dart';
import 'package:otlob_app/design_system/tokens/radius.dart';
import 'package:otlob_app/motion/haptics.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/state/auth_providers.dart';
import 'package:otlob_app/state/shop_identity.dart';
import 'package:otlob_app/state/shop_notice.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/widgets/app_text_field.dart';
import 'package:otlob_app/widgets/auth_bits.dart';
import 'package:otlob_app/widgets/otlob_snack.dart';
import 'package:otlob_app/widgets/primary_button.dart';
import 'package:otlob_app/widgets/staggered_column.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  bool _rememberMe = true;

  /// The shop's own sentence when it refuses the pair. It was written into
  /// shopNoticeProvider and read by nothing, so a shop refusal was silent.
  String? _shopRefusal;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  /// Signs into the shop with the pair the app just accepted.
  ///
  /// A failure here is not a failure to sign in: it is remembered, and the
  /// checkout is the one place that asks for what the shop needs.
  Future<void> _signIntoShop(String email, String password) async {
    try {
      await ref.read(shopIdentityProvider).signIn(email: email.trim(), password: password);
    } on ApiException catch (error) {
      ref.read(shopNoticeProvider.notifier).state = errorSentence(error, subject: 'signing you in');
    }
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
    final ok = await auth.signInWithEmail(
      email: _email.text,
      password: _password.text,
    );
    if (!mounted) {
      return;
    }
    if (ok) {
      // The app is signed in. The shop's own account is a second identity
      // behind the same pair of words, so it is signed in too - quietly, and
      // without ever turning a shop problem into a refusal of the sign-in the
      // person just made.
      unawaited(_signIntoShop(_email.text, _password.text));
      context.go(AppRoutes.home);
    } else {
      Haptics.failed();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          OtlobSnack.message(auth.error ?? 'Sign in did not complete.'),
        );
    }
  }

  Future<void> _signInWithGitHub() async {
    final auth = ref.watch(authProvider);
    if (auth == null) {
      _notice(
        'Sign-in is not connected yet. Check the connection and try again.',
      );
      return;
    }
    final ok = await auth.signInWithGitHub();
    if (!mounted) {
      return;
    }
    if (ok) {
      // The app is signed in. The shop's own account is a second identity
      // behind the same pair of words, so it is signed in too - quietly, and
      // without ever turning a shop problem into a refusal of the sign-in the
      // person just made.
      unawaited(_signIntoShop(_email.text, _password.text));
      context.go(AppRoutes.home);
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          OtlobSnack.message(auth.error ?? 'GitHub sign-in failed.'),
        );
    }
  }

  /// Sends the reset mail to the address typed above.
  ///
  /// The frame draws the link inside the remember row, so there is no second
  /// field to fill: the address is the one in the email field, and the answer
  /// is a line at the bottom of the screen either way.
  Future<void> _sendReset() async {
    final auth = ref.watch(authProvider);
    final email = _email.text.trim();
    if (email.isEmpty || !email.contains('@') || !email.contains('.')) {
      _notice('Type the email you signed up with, then tap Forgot password.');
      return;
    }
    if (auth == null) {
      _comingSoon('Password reset');
      return;
    }
    final failure = await auth.sendPasswordReset(email);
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
      ..showSnackBar(OtlobSnack.message(message));
  }

  void _comingSoon(String label) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(OtlobSnack.message('$label is coming soon.'));
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<String?>(shopNoticeProvider, (_, sentence) {
      if (sentence == null || !mounted || sentence == _shopRefusal) {
        return;
      }
      setState(() => _shopRefusal = sentence);
    });

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 26, 24, 26),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 52,
                ),
                child: IntrinsicHeight(
                  // Three groups held apart across the height: who you are
                  // signing in to, the form itself, and what waits after it.
                  // Before this the form sat at the top of a screen whose lower
                  // half was empty, which reads as a layout that ran out.
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          // The mark, on the first screen a person meets. This
                          // is the one place it is least optional, so it draws
                          // itself here rather than appearing finished.
                          const OtlobLogoArrival(
                            size: LogoSize.card,
                            loop: false,
                          ),
                          const SizedBox(height: 22),
                          Text(
                            'Welcome back',
                            style: AppTextStyles.display.copyWith(fontSize: 26),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            'Sign in to pick up where you left off.',
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.mutedBlue,
                            ),
                          ),
                        ],
                      ),
                      StaggeredColumn(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          AppTextField(
                            label: 'Email',
                            // An instruction, not an invented address: the field asks for
                            // the same thing the password field asks for, instead of one
                            // field having a placeholder and the other having none.
                            hint: 'Enter your email',
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            validator: (value) {
                              final text = value?.trim() ?? '';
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
                            validator: (value) {
                              if ((value ?? '').length < 6) {
                                return 'Password must be at least 6 characters';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 19),
                          // A Wrap, not a Row: at a large text size the two
                          // controls cannot sit side by side, and truncating
                          // both to "Remem..." and "Forgot p..." is worse than
                          // letting the second one take its own line.
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 12,
                            runSpacing: 4,
                            children: <Widget>[
                              // The box and its words are one control, so a
                              // press anywhere on either answers.
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () =>
                                    setState(() => _rememberMe = !_rememberMe),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 160,
                                      ),
                                      width: 22,
                                      height: 22,
                                      decoration: BoxDecoration(
                                        color: AppColors.surface,
                                        borderRadius: BorderRadius.circular(OtlobRadius.control),
                                        border: Border.all(
                                          color: _rememberMe
                                              ? AppColors.ink
                                              : AppColors.line,
                                          width: 1.4,
                                        ),
                                      ),
                                      child: _rememberMe
                                          ? const Icon(
                                              Icons.check_rounded,
                                              size: 16,
                                              color: AppColors.ink,
                                            )
                                          : null,
                                    ),
                                    const SizedBox(width: 9),
                                    const Flexible(
                                      child: Text(
                                        'Remember me',
                                        maxLines: 2,
                                        style: AppTextStyles.meta,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              FocusHalo(
                                radius: 10,
                                child: TextButton(
                                  onPressed: _sendReset,
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.primary,
                                    padding: EdgeInsets.zero,
                                    minimumSize: const Size(0, 32),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: Text(
                                    'Forgot password',
                                    // Two lines rather than a truncated word: at
                                    // 200% "Forgot password" is wider than the
                                    // screen, and its longest word still fits.
                                    maxLines: 2,
                                    textAlign: TextAlign.right,
                                    style: AppTextStyles.meta.copyWith(
                                      // The quietest thing on the row: nobody
                                      // arrives wanting to reset.
                                      color: AppColors.muted,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (_shopRefusal != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: Text(
                                _shopRefusal!,
                                style: AppTextStyles.meta.copyWith(
                                  color: AppColors.danger,
                                ),
                              ),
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
                                icon: const GitMark(),
                                onPressed: _signInWithGitHub,
                              ),
                            ],
                          ),
                          const SizedBox(height: 26),
                          AuthLink(
                            prompt: "Don't have an account? ",
                            actionLabel: 'Sign up',
                            onPressed: () =>
                                context.pushReplacement(AppRoutes.signup),
                          ),
                        ],
                      ),
                      const _FirstOrderCard(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The line the app already says on its home banner, in the space under the
/// form, so the lower half of the first screen carries something true rather
/// than air.
class _FirstOrderCard extends StatelessWidget {
  const _FirstOrderCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: AppColors.primaryTint,
        borderRadius: BorderRadius.circular(OtlobRadius.field),
      ),
      child: Row(
        children: <Widget>[
          const Icon(
            Icons.local_shipping_outlined,
            size: 20,
            color: AppColors.primaryStrong,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  BrandCopy.firstOrderOffer,
                  style: AppTextStyles.cardTitle.copyWith(fontSize: 13),
                ),
                const SizedBox(height: 2),
                Text(
                  BrandCopy.firstOrderCodeLine,
                  style: AppTextStyles.meta.copyWith(color: AppColors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
