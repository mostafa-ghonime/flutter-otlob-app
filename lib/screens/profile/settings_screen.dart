import 'package:flutter/material.dart';

import '../../models/app_settings.dart';
import '../../services/app_services.dart';
import '../../services/auth_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';

/// The preferences the account keeps: what the app tells you about, and how.
///
/// Each switch writes straight to the account document, so it holds after a
/// reload and on the next device. When the write cannot reach the network the
/// screen says the change is local instead of pretending it saved.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  AppSettings _settings = const AppSettings();
  bool _loading = true;

  String get _uid => AuthScope.maybeOf(context)?.user?.uid ?? 'local';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final AppSettings settings =
        await AppServices.profile?.loadSettings(_uid) ?? const AppSettings();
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
    await AppServices.profile?.saveSettings(_uid, next);
    if (!mounted) {
      return;
    }
    final bool failed = AppServices.profile?.lastWriteFailed ?? false;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(failed
              ? 'Saved on this device. The account could not be reached.'
              : 'Saved to your account.'),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final String who = AuthScope.maybeOf(context)?.user?.email ?? 'Not signed in on this device';
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: AppBar(
        title: const Text('Settings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
              children: <Widget>[
                Text('What we tell you about', style: AppTextStyles.screenTitle),
                const SizedBox(height: 4),
                Text('Notifications go to the bell in the top bar and to this account.',
                    style: AppTextStyles.meta),
                const SizedBox(height: 16),
                _Card(
                  children: <Widget>[
                    _Switch(
                      title: 'Order updates',
                      subtitle: 'When the kitchen starts and when the rider is close',
                      value: _settings.orderUpdates,
                      onChanged: (bool value) => _write(_settings.copyWith(orderUpdates: value)),
                    ),
                    const _Divider(),
                    _Switch(
                      title: 'Offers and new items',
                      subtitle: 'At most twice a week',
                      value: _settings.offers,
                      onChanged: (bool value) => _write(_settings.copyWith(offers: value)),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text('On this device', style: AppTextStyles.section),
                const SizedBox(height: 10),
                _Card(
                  children: <Widget>[
                    _Switch(
                      title: 'Sounds',
                      subtitle: 'A short tone when an order changes state',
                      value: _settings.sounds,
                      onChanged: (bool value) => _write(_settings.copyWith(sounds: value)),
                    ),
                    const _Divider(),
                    _Switch(
                      title: 'Email receipts',
                      subtitle: 'A copy of every order to your email',
                      value: _settings.receipts,
                      onChanged: (bool value) => _write(_settings.copyWith(receipts: value)),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text('Account', style: AppTextStyles.section),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Row(
                    children: <Widget>[
                      const Icon(Icons.account_circle_outlined, color: AppColors.mutedBlue),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text('Signed in as', style: AppTextStyles.meta),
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
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(children: children),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) =>
      const Divider(height: 1, thickness: 1, color: AppColors.line, indent: 16, endIndent: 16);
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
    return SwitchListTile.adaptive(
      value: value,
      onChanged: onChanged,
      contentPadding: const EdgeInsets.fromLTRB(16, 6, 12, 6),
      title: Text(title, style: AppTextStyles.cardTitle),
      subtitle: Text(subtitle, style: AppTextStyles.meta),
      activeThumbColor: Colors.white,
      activeTrackColor: AppColors.primary,
    );
  }
}
