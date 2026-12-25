import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/data/api/api_exception.dart';
import 'package:otlob_app/data/api/error_copy.dart';
import 'package:otlob_app/state/auth_providers.dart';
import 'package:otlob_app/state/shop_identity.dart';
import 'package:otlob_app/state/shop_signup_details.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/widgets/app_text_field.dart';
import 'package:otlob_app/widgets/primary_button.dart';

/// The one place the shop asks for an email, and the only place it does.
///
/// A person who signed in with GitHub has browsed, searched and filled a cart
/// like anyone else. Placing the order is the first thing the shop cannot do
/// without its own account, so it is asked for here - as the next step in what
/// they were already doing, in one sentence, with their cart still behind it.
/// Nothing is refused: they were never told no.
Future<bool> finishInShop(BuildContext context, WidgetRef ref) async {
  final done = await showDialog<bool>(
    context: context,
    builder: (context) => const _FinishInShopDialog(),
  );
  return done ?? false;
}

class _FinishInShopDialog extends ConsumerStatefulWidget {
  const _FinishInShopDialog();

  @override
  ConsumerState<_FinishInShopDialog> createState() => _FinishInShopDialogState();
}

class _FinishInShopDialogState extends ConsumerState<_FinishInShopDialog> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();

  /// Asked for only when the app does not already have it. The shop's account
  /// needs a phone number, and a person who signed up in an earlier session or
  /// with GitHub has never given one here: without this field the shop refuses
  /// the registration and there is nothing on the sheet they could do about it.
  final TextEditingController _phone = TextEditingController();
  bool get _needsPhone =>
      (ref.read(shopSignUpDetailsProvider)?.phone ?? '').trim().isEmpty;
  String? _failure;
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      final phone = _needsPhone ? _phone.text.trim() : null;
      await ref.read(shopIdentityProvider).signIn(
        email: _email.text.trim(),
        password: _password.text,
        // The name the app already knows. The shop's account needs one, and the
        // sheet asks for an email and a password only: sending nothing here
        // made the registration fail on a field the person was never shown.
        displayName: ref.read(authProvider)?.user?.displayName,
        phoneNumber: phone,
      );
      // Remembered for the session, so the same person is not asked for the
      // same phone twice in one run.
      if (phone != null && phone.isNotEmpty) {
        final known = ref.read(shopSignUpDetailsProvider);
        ref.read(shopSignUpDetailsProvider.notifier).details = (
          name: known?.name ?? ref.read(authProvider)?.user?.displayName ?? '',
          phone: phone,
        );
      }
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (mounted) setState(() => _failure = errorSentence(error, subject: 'your account at the shop'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      title: const Text('Sign in to place your order'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text(
            'Your cart is ready. Sign in with your email to finish the order.',
            style: AppTextStyles.body,
          ),
          const SizedBox(height: 14),
          AppTextField(controller: _email, label: 'Email', hint: 'you@example.com'),
          const SizedBox(height: 10),
          AppTextField(controller: _password, label: 'Password', hint: 'Your password', obscure: true),
          if (_needsPhone) ...<Widget>[
            const SizedBox(height: 10),
            AppTextField(
              controller: _phone,
              label: 'Phone number',
              hint: 'The shop needs one on the account',
              keyboardType: TextInputType.phone,
            ),
          ],
          if (_failure != null) ...<Widget>[
            const SizedBox(height: 10),
            Text(_failure!, style: AppTextStyles.meta.copyWith(color: AppColors.danger)),
          ],
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
          child: const Text('Not now'),
        ),
        PrimaryButton(label: _busy ? 'Signing in…' : 'Sign in', onPressed: _busy ? null : _submit),
      ],
    );
  }
}
