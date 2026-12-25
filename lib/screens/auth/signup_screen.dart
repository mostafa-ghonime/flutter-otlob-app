import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/data/api/api_exception.dart';
import 'package:otlob_app/data/api/error_copy.dart';
import 'package:otlob_app/design_system/glyphs/git_mark.dart';
import 'package:otlob_app/motion/haptics.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/state/auth_providers.dart';
import 'package:otlob_app/state/shop_identity.dart';
import 'package:otlob_app/state/shop_notice.dart';
import 'package:otlob_app/state/shop_signup_details.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/widgets/app_text_field.dart';
import 'package:otlob_app/widgets/auth_bits.dart';
import 'package:otlob_app/widgets/otlob_snack.dart';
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

  /// Set when the server says the address already has an account. It is drawn
  /// under the email field, where the person is looking, and it stays there
  /// until they change the address. The transient toast this replaced said the
  /// same sentence for four seconds at the bottom of the screen and then took
  /// it away, which read as nothing happening at all.
  String? _emailTaken;

  /// The shop's own sentence, when it refuses the account it is asked to make.
  /// It was written into shopNoticeProvider and read by nothing, so the button
  /// stopped and the person was told nothing at all. It is drawn here, under
  /// the fields, in the same voice as a field's own error.
  String? _shopRefusal;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  /// Makes the shop's account, quietly, with the pair the app just created.
  ///
  /// A shop problem is not a failed sign-up: the person is in the app either
  /// way, and the checkout is where the shop asks for what it still needs.
  /// Returns true when the shop account exists and is signed in. A shop that
  /// already knows the email is not a failure: the pair is the same one, so it
  /// signs in. Any other refusal is reported here, at the form the person is
  /// filling in.
  Future<bool> _joinShop(String name, String email, String password, String phone) async {
    try {
      await ref.read(shopIdentityProvider).signIn(
        email: email.trim(),
        password: password,
        displayName: name,
        phoneNumber: phone,
      );
      return true;
    } on ApiException catch (error) {
      ref.read(shopNoticeProvider.notifier).state =
          errorSentence(error, subject: 'creating your account');
      return false;
    }
  }

  void _hearTheShop(String? sentence) {
    if (!mounted || sentence == null || sentence == _shopRefusal) {
      return;
    }
    setState(() => _shopRefusal = sentence);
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
    // The two fields the shop's account needs are remembered here, where the
    // person typed them: the app's own user carries an email and nothing else,
    // and the shop registration built from it went out with no phone.
    ref.read(shopSignUpDetailsProvider.notifier).details = (
      name: _name.text.trim(),
      phone: _phone.text.trim(),
    );
    // The shop's account is made first, from the four things this form
    // collected. Made after the app's account it was the checkout sheet that
    // ended up doing it, so a brand-new person shopped and was then asked for
    // the same email and password again before they could order. Made here, a
    // fresh account already has its shop account and the sheet never appears
    // for it; the sheet stays for GitHub sign-ins and older accounts.
    final joined = await _joinShop(
      _name.text.trim(),
      _email.text.trim(),
      _password.text,
      _phone.text.trim(),
    );
    if (!mounted) {
      return;
    }
    if (!joined) {
      // The shop refused the account, and its sentence is on screen. No app
      // account is made for a person who cannot order.
      Haptics.failed();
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
      return;
    }
    Haptics.failed();
    final message = auth.error ?? 'The account could not be created.';
    if (message.contains('already uses that email')) {
      setState(() => _emailTaken = message);
      _formKey.currentState?.validate();
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(OtlobSnack.message(message));
  }

  void _notice(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(OtlobSnack.message(message));
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<String?>(shopNoticeProvider, (_, sentence) {
      _hearTheShop(sentence);
    });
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
                  onChanged: (_) {
                    if (_emailTaken != null) setState(() => _emailTaken = null);
                    if (_shopRefusal != null) {
                      setState(() => _shopRefusal = null);
                    }
                  },
                  validator: (value) {
                    if (_emailTaken != null) {
                      return 'An account already uses that email address.';
                    }
                    final text = value?.trim() ?? '';
                    if (!text.contains('@') || !text.contains('.')) {
                      return 'Enter a valid email address';
                    }
                    return null;
                  },
                ),
                if (_emailTaken != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Row(
                      children: <Widget>[
                        TextButton(
                          onPressed: () => context.go(AppRoutes.login),
                          child: const Text('Log in instead'),
                        ),
                      ],
                    ),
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
                  onChanged: (_) {
                    if (_shopRefusal != null) {
                      setState(() => _shopRefusal = null);
                    }
                  },
                  // The shop's own rule, asked before a request is spent on a
                  // refusal: the shop account is made with this same pair, so
                  // a password the shop will not take is a sign-up that cannot
                  // finish, and it has to say so here rather than at checkout.
                  // The sentence says whose rule it is, because a person who
                  // reads it as the app's opinion has nothing to act on.
                  validator: (value) => ShopIdentity.meetsShopPasswordRule(
                    value ?? '',
                  )
                      ? null
                      : 'The shop asks for 6 to 10 characters, with a capital '
                            'letter, a small letter, a number and a symbol',
                ),
                if (_shopRefusal != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      _shopRefusal!,
                      style: AppTextStyles.meta.copyWith(
                        color: AppColors.danger,
                      ),
                    ),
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
