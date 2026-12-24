import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/components/focus_ring.dart';
import 'package:otlob_app/design_system/tokens/radius.dart';
import 'package:otlob_app/models/app_settings.dart';
import 'package:otlob_app/router/router_extensions.dart';
import 'package:otlob_app/state/auth_providers.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/widgets/otlob_snack.dart';
import 'package:otlob_app/widgets/staggered_list_view.dart';

/// The preferences the account keeps: what the app tells you about, and how.
///
/// Each switch writes straight to the account document, so it holds after a
/// reload and on the next device. When the write cannot reach the network the
/// screen says the change is local instead of pretending it saved.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  AppSettings _settings = const AppSettings();
  bool _loading = true;

  String get _uid => ref.watch(authProvider)?.user?.uid ?? 'local';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final settings =
        await ref.watch(profileProvider)?.loadSettings(_uid) ??
        const AppSettings();
    if (!mounted) {
      return;
    }
    setState(() {
      _settings = settings;
      _loading = false;
    });
  }

  Future<void> _write(AppSettings next) async {
    setState(() => _settings = next);
    await ref.watch(profileProvider)?.saveSettings(_uid, next);
    if (!mounted) {
      return;
    }
    final failed = ref.watch(profileProvider)?.lastWriteFailed ?? false;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        OtlobSnack.message(
          failed
              // The profile repository keeps a session cache, not storage:
              // after a reload the change is gone. "Saved on this device" was
              // the same promise the checkout made and could not keep.
              ? 'Saved for this session only. The account could not be '
                  'reached, so this will not survive a reload.'
              : 'Saved to your account.',
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final who =
        ref.watch(authProvider)?.user?.email ?? 'Not signed in on this device';
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: AppBar(
        title: const Text('Settings'),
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
          ? const Center(child: CircularProgressIndicator())
          : StaggeredListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
              children: <Widget>[
                const Text(
                  'What we tell you about',
                  style: AppTextStyles.screenTitle,
                ),
                const SizedBox(height: 4),
                const Text(
                  'Order updates arrive in the bell at the top of Home while you are '
                  'signed in. They are written by the app as it sees each order event, '
                  'so nothing arrives while it is closed.',
                  style: AppTextStyles.meta,
                ),
                const SizedBox(height: 16),
                _Card(
                  children: <Widget>[
                    _Switch(
                      title: 'Order updates',
                      subtitle:
                          'When an order is placed, when the kitchen starts, and when it arrives',
                      value: _settings.orderUpdates,
                      onChanged: (value) =>
                          _write(_settings.copyWith(orderUpdates: value)),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text('Account', style: AppTextStyles.section),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(OtlobRadius.xl),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Row(
                    children: <Widget>[
                      const Icon(
                        Icons.account_circle_outlined,
                        color: AppColors.mutedBlue,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            const Text(
                              'Signed in as',
                              style: AppTextStyles.meta,
                            ),
                            const SizedBox(height: 2),
                            Text(who, style: AppTextStyles.cardTitle),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    // A Material, not a decorated box: a ListTile paints its background and its
    // ink on the nearest Material above it, so a coloured box in between hides
    // both. The card looks the same; the rows keep their ripple.
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(OtlobRadius.xl),
        side: const BorderSide(color: AppColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}

class _Switch extends StatelessWidget {
  const _Switch({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return FocusHalo(
      radius: OtlobRadius.xl,
      child: SwitchListTile.adaptive(
        value: value,
        onChanged: onChanged,
        contentPadding: const EdgeInsets.fromLTRB(16, 6, 12, 6),
        title: Text(title, style: AppTextStyles.cardTitle),
        subtitle: Text(subtitle, style: AppTextStyles.meta),
        activeThumbColor: Colors.white,
        activeTrackColor: AppColors.primary,
      ),
    );
  }
}
