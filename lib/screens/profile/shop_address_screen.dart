import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/data/api/api_exception.dart';
import 'package:otlob_app/data/api/error_copy.dart';
import 'package:otlob_app/models/account_models.dart';
import 'package:otlob_app/router/router_extensions.dart';
import 'package:otlob_app/state/store_providers.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/widgets/app_text_field.dart';
import 'package:otlob_app/widgets/error_retry.dart';
import 'package:otlob_app/widgets/otlob_snack.dart';
import 'package:otlob_app/widgets/page_title.dart';
import 'package:otlob_app/widgets/primary_button.dart';

/// The one address the shop keeps.
///
/// The API holds a single address per account, with five parts and no label
/// and no phone. This screen asks for exactly those five and says so; it does
/// not pretend there is a list of saved addresses behind it, because there is
/// not one to save to.
class ShopAddressScreen extends ConsumerWidget {
  const ShopAddressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final address = ref.watch(addressProvider);
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 20, 0),
              child: Row(
                children: <Widget>[
                  IconButton(
                    onPressed: () => context.popIfPossible(),
                    icon: const Icon(Icons.arrow_back_rounded),
                    color: AppColors.ink,
                  ),
                  const Expanded(
                    child: PageTitle(title: 'Delivery address', subtitle: 'Kept on your shop account'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: address.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => ErrorRetry(
                  subject: 'Your address',
                  message: errorSentence(error, subject: 'your address'),
                  onRetry: () => ref.invalidate(addressProvider),
                ),
                data: (saved) => _Form(saved: saved),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Form extends ConsumerStatefulWidget {
  const _Form({this.saved});

  final PostalAddress? saved;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  late final TextEditingController _first = TextEditingController(text: widget.saved?.firstName ?? '');
  late final TextEditingController _last = TextEditingController(text: widget.saved?.lastName ?? '');
  late final TextEditingController _street = TextEditingController(text: widget.saved?.street ?? '');
  late final TextEditingController _city = TextEditingController(text: widget.saved?.city ?? '');
  late final TextEditingController _country = TextEditingController(text: widget.saved?.country ?? 'Egypt');
  bool _busy = false;

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    _street.dispose();
    _city.dispose();
    _country.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_form.currentState?.validate() != true) return;
    setState(() => _busy = true);
    try {
      await ref.read(storeApiProvider).saveAddress(
        PostalAddress(
          firstName: _first.text.trim(),
          lastName: _last.text.trim(),
          street: _street.text.trim(),
          city: _city.text.trim(),
          country: _country.text.trim(),
        ),
      );
      ref.invalidate(addressProvider);
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(OtlobSnack.message('Address saved'));
      }
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(OtlobSnack.message(errorSentence(error, subject: 'your address')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 26),
        children: <Widget>[
          AppTextField(controller: _first, label: 'First name', hint: 'Enter your first name'),
          const SizedBox(height: 12),
          AppTextField(controller: _last, label: 'Last name', hint: 'Enter your last name'),
          const SizedBox(height: 12),
          AppTextField(controller: _street, label: 'Street', hint: 'Street and building'),
          const SizedBox(height: 12),
          AppTextField(controller: _city, label: 'City', hint: 'Enter your city'),
          const SizedBox(height: 12),
          AppTextField(controller: _country, label: 'Country', hint: 'Enter your country'),
          const SizedBox(height: 20),
          const Text(
            'The shop keeps one address per account. Saving replaces it.',
            style: AppTextStyles.meta,
          ),
          const SizedBox(height: 14),
          PrimaryButton(label: _busy ? 'Saving…' : 'Save address', onPressed: _busy ? null : _save),
        ],
      ),
    );
  }
}
