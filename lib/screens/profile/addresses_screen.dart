import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/design_system/components/focus_ring.dart';
import 'package:otlob_app/design_system/components/glass.dart';
import 'package:otlob_app/design_system/tokens/radius.dart';
import 'package:otlob_app/dev/state_harness.dart';
import 'package:otlob_app/models/saved_address.dart';
import 'package:otlob_app/router/router_extensions.dart';
import 'package:otlob_app/screens/profile/shop_address_screen.dart';
import 'package:otlob_app/state/auth_providers.dart';
import 'package:otlob_app/state/store_providers.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/widgets/app_sheet.dart';
import 'package:otlob_app/widgets/primary_button.dart';
import 'package:otlob_app/widgets/shimmer.dart';
import 'package:otlob_app/widgets/staggered_list_view.dart';

/// Where the app delivers to: the addresses on the account, one of them the
/// default, and a form that adds or edits one.
class AddressesScreen extends ConsumerStatefulWidget {
  const AddressesScreen({super.key});

  @override
  ConsumerState<AddressesScreen> createState() => _AddressesScreenState();
}

class _AddressesScreenState extends ConsumerState<AddressesScreen> {
  List<SavedAddress> _addresses = const <SavedAddress>[];
  bool _loading = true;

  String get _uid => ref.watch(authProvider)?.user?.uid ?? 'local';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final forced = forcedState('addresses');
    if (forced == 'empty') {
      setState(() {
        _addresses = const <SavedAddress>[];
        _loading = false;
      });
      return;
    }
    if (forced == 'loading') {
      return;
    }
    final addresses =
        await ref.watch(profileProvider)?.loadAddresses(_uid) ??
        const <SavedAddress>[];
    if (!mounted) {
      return;
    }
    setState(() {
      _addresses = addresses;
      _loading = false;
    });
  }

  Future<void> _persist(List<SavedAddress> addresses) async {
    setState(() => _addresses = addresses);
    await ref.watch(profileProvider)?.saveAddresses(_uid, addresses);
  }

  Future<void> _edit({SavedAddress? existing}) async {
    final result = await showAppSheet<SavedAddress>(
      context: context,
      builder: (context) => _AddressSheet(existing: existing),
    );
    if (result == null) {
      return;
    }
    final next = <SavedAddress>[
      for (final SavedAddress address in _addresses)
        if (address.id != result.id) address,
      result,
    ];
    await _persist(_makeDefaultIfFirst(next));
  }

  List<SavedAddress> _makeDefaultIfFirst(List<SavedAddress> addresses) {
    final hasDefault = addresses.any((address) => address.isDefault);
    if (hasDefault) {
      return addresses;
    }
    return <SavedAddress>[
      for (int i = 0; i < addresses.length; i++)
        if (i == 0) addresses[i].copyWith(isDefault: true) else addresses[i],
    ];
  }

  Future<void> _remove(SavedAddress address) async {
    await _persist(
      _makeDefaultIfFirst(
        _addresses
            .where((item) => item.id != address.id)
            .toList(growable: false),
      ),
    );
  }

  Future<void> _makeDefault(SavedAddress address) async {
    await _persist(<SavedAddress>[
      for (final SavedAddress item in _addresses)
        item.copyWith(isDefault: item.id == address.id),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    // The shop keeps one address, in its own five parts. When the shop holds
    // the account, that address is the address: a list of saved ones would be
    // a promise this API cannot keep.
    if (ref.watch(apiSessionProvider) != null) {
      return const ShopAddressScreen();
    }
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: AppBar(
        title: const Text('My Address'),
        leading: FocusHalo(
          shape: BoxShape.circle,
          child: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            tooltip: 'Back',
            onPressed: () => context.popIfPossible(),
          ),
        ),
      ),
      body: _loading
          ? const _AddressesSkeleton()
          : StaggeredListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
              children: <Widget>[
                const Text('Deliver to', style: AppTextStyles.screenTitle),
                const SizedBox(height: 4),
                Text(
                  _addresses.isEmpty
                      ? 'No saved address yet. Add the one you order to most.'
                      : '${_addresses.length} saved, used at checkout and on every order.',
                  style: AppTextStyles.meta,
                ),
                const SizedBox(height: 18),
                for (final SavedAddress address in _addresses) ...<Widget>[
                  _AddressCard(
                    address: address,
                    onEdit: () => _edit(existing: address),
                    onDelete: () => _remove(address),
                    onMakeDefault: () => _makeDefault(address),
                  ),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 8),
                PrimaryButton(
                  label: _addresses.isEmpty
                      ? 'Add an address'
                      : 'Add another address',
                  icon: Icons.add_location_alt_outlined,
                  onPressed: _edit,
                ),
              ],
            ),
    );
  }
}

class _AddressCard extends StatelessWidget {
  const _AddressCard({
    required this.address,
    required this.onEdit,
    required this.onDelete,
    required this.onMakeDefault,
  });

  final SavedAddress address;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onMakeDefault;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(OtlobRadius.xl),
        border: Border.all(
          color: address.isDefault ? AppColors.primary : AppColors.line,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: address.isDefault
                      ? AppColors.primarySoft
                      : AppColors.surfaceSoft,
                  borderRadius: BorderRadius.circular(OtlobRadius.pill),
                ),
                child: Text(
                  address.isDefault
                      ? '${address.label} · Default'
                      : address.label,
                  style: AppTextStyles.meta.copyWith(
                    fontWeight: FontWeight.w600,
                    color: address.isDefault
                        ? AppColors.primary
                        : AppColors.body,
                  ),
                ),
              ),
              const Spacer(),
              FocusHalo(
                shape: BoxShape.circle,
                child: IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  tooltip: 'Edit address',
                  onPressed: onEdit,
                ),
              ),
              FocusHalo(
                shape: BoxShape.circle,
                child: IconButton(
                  icon: const Icon(Icons.delete_outline, size: 20),
                  tooltip: 'Remove address',
                  onPressed: onDelete,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(address.line, style: AppTextStyles.cardTitle),
          const SizedBox(height: 4),
          Text(address.phone, style: AppTextStyles.meta),
          if (!address.isDefault) ...<Widget>[
            const SizedBox(height: 10),
            TextButton.icon(
              onPressed: onMakeDefault,
              icon: const Icon(Icons.check_circle_outline, size: 18),
              label: const Text('Use as default'),
            ),
          ],
        ],
      ),
    );
  }
}

/// The add / edit form. It returns the address it built, or null when closed.
class _AddressSheet extends StatefulWidget {
  const _AddressSheet({this.existing});

  final SavedAddress? existing;

  @override
  State<_AddressSheet> createState() => _AddressSheetState();
}

class _AddressSheetState extends State<_AddressSheet> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  late final TextEditingController _label = TextEditingController(
    text: widget.existing?.label ?? 'Home',
  );
  late final TextEditingController _line = TextEditingController(
    text: widget.existing?.line ?? '',
  );
  late final TextEditingController _phone = TextEditingController(
    text: widget.existing?.phone ?? '',
  );

  @override
  void dispose() {
    _label.dispose();
    _line.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _submit() {
    if (_form.currentState?.validate() != true) {
      return;
    }
    context.pop(
      SavedAddress(
        id:
            widget.existing?.id ??
            DateTime.now().microsecondsSinceEpoch.toString(),
        label: _label.text.trim(),
        line: _line.text.trim(),
        phone: _phone.text.trim(),
        isDefault: widget.existing?.isDefault ?? false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: GlassSurface(
        radius: 24,
        blur: 18,
        child: Container(
          decoration: const BoxDecoration(
            // With glass on, the pane draws the fill: a second white layer
            // here stacked on top of it and made the surface opaque - the
            // sheet measured the same colour over every background behind it.
            color: glassSurfaces ? Colors.transparent : AppColors.surface,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(24),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                widget.existing == null ? 'New address' : 'Edit address',
                style: AppTextStyles.section,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _label,
                decoration: const InputDecoration(
                  labelText: 'Label, for example Home or Work',
                ),
                validator: (value) => (value ?? '').trim().isEmpty
                    ? 'Give this address a label.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _line,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Street, building, floor, apartment',
                ),
                validator: (value) => (value ?? '').trim().length < 8
                    ? 'Write the address the rider should look for.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone for the rider',
                ),
                validator: (value) => (value ?? '').trim().length < 8
                    ? 'Add a phone number.'
                    : null,
              ),
              const SizedBox(height: 20),
              PrimaryButton(label: 'Save address', onPressed: _submit),
            ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The page while the addresses are on their way: the title, the line under it
/// and two cards, in blocks. A spinner in the middle of an empty page says
/// nothing about what is coming; this is the page itself, greyed.
class _AddressesSkeleton extends StatelessWidget {
  const _AddressesSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
      physics: const NeverScrollableScrollPhysics(),
      children: const <Widget>[
        ShimmerBox(height: 26, width: 150, radius: 8),
        SizedBox(height: 10),
        ShimmerBox(height: 14, width: 270, radius: 7),
        SizedBox(height: 22),
        ShimmerBox(height: 108, radius: 20),
        SizedBox(height: 10),
        ShimmerBox(height: 108, radius: 20),
        SizedBox(height: 18),
        ShimmerBox(height: 52, radius: 26),
      ],
    );
  }
}
