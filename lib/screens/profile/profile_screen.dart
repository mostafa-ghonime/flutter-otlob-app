import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/state/auth_providers.dart';
import 'package:otlob_app/state/cart_providers.dart';
import 'package:otlob_app/state/favourites_providers.dart';
import 'package:otlob_app/state/store_providers.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/widgets/app_bottom_nav.dart';
import 'package:otlob_app/widgets/menu_tile.dart';
import 'package:otlob_app/widgets/otlob_snack.dart';
import 'package:otlob_app/widgets/page_title.dart';
import 'package:otlob_app/widgets/press_scale.dart';
import 'package:otlob_app/widgets/primary_button.dart';
import 'package:otlob_app/widgets/profile_header_card.dart';
import 'package:otlob_app/widgets/section_header.dart';
import 'package:otlob_app/widgets/shop_session_notice.dart';

/// The person's page: who they are, what they have saved, and the way out.
///
/// It follows the same rule as every screen since the home: the shell is solid
/// on the frame the screen is first painted - the title row, the identity card,
/// the three numbers and the two section heads - and only the menu rows under
/// them arrive on the stagger. A page that fades in as a whole is a page that
/// is blank while it arrives, and a page that leaves its body empty while the
/// rows travel is the same fault one step later.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  /// How many orders the account has, and how many addresses. Both come from
  /// the same places the Orders and Addresses screens read, so the numbers on
  /// this page cannot disagree with the pages they lead to. Null means "not
  /// known yet", which draws a small shimmer rather than a zero: a zero is a
  /// fact and this is not one yet.
  int? _orders;
  int? _addresses;

  /// True when a number cannot be known on this build - no store behind the
  /// account, or a load that did not answer. The tile then shows a dash rather
  /// than a shimmer that never stops, because a shimmer is a promise and this
  /// is an answer.
  bool _noOrders = false;
  bool _noAddresses = false;
  StreamSubscription<Object?>? _ordersSub;

  @override
  void initState() {
    super.initState();
    // After the first frame: the shell must be painted before anything reaches
    // for a repository, so the screen never opens on nothing.
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    if (!mounted) {
      return;
    }
    // The shop is the account the orders and the address actually belong to.
    // When there is a shop session, this page counts what the shop holds and
    // leaves Firebase alone, so the two can never disagree on screen.
    final shop = ref.read(apiSessionProvider);
    if (shop != null) {
      await _loadFromShop();
      return;
    }
    final auth = ref.read(authProvider);
    final uid = auth?.user?.uid;
    if (uid == null) {
      return;
    }
    final gateway = ref.read(ordersProvider);
    if (gateway == null) {
      setState(() => _noOrders = true);
    } else {
      _ordersSub = gateway.watch(uid).listen(
        (orders) {
          if (mounted) {
            setState(() => _orders = orders.length);
          }
        },
        onError: (Object _) {},
      );
    }
    final profile = ref.read(profileProvider);
    if (profile == null) {
      if (mounted) {
        setState(() => _noAddresses = true);
      }
      return;
    }
    final addresses = await profile.loadAddresses(uid);
    if (mounted) {
      setState(() {
        _addresses = addresses.length;
        _noAddresses = false;
      });
    }
  }

  @override
  void dispose() {
    unawaited(_ordersSub?.cancel());
    super.dispose();
  }

  void _comingSoon(String label) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(OtlobSnack.message('$label is coming soon.'));
  }

  Future<void> _logOut() async {
    // Both sessions go, and both go before the screen changes. The old order
    // started the app's sign-out without waiting for it and cleared the shop's
    // from a callback that ran after the screen had gone, so nothing was
    // cleared and the next screen still read the account as signed in.
    final auth = ref.read(authProvider);
    final shop = ref.read(apiSessionProvider.notifier);
    ref.read(cartProvider).clear();
    await auth?.signOut();
    shop.signOut();
    ref.invalidate(basketProvider);
    ref.invalidate(addressProvider);
    ref.invalidate(shopOrdersProvider);
    if (!mounted) {
      return;
    }
    context.go(AppRoutes.login);
  }

  /// The page is one piece. The profile is a list of doors, not a feed: a
  /// stagger here only ever leaves gaps where the rows have not arrived yet,
  /// which is the same fault as a screen that fades in as a whole, one step
  /// later. The motion on this screen is the press, the shimmer on a number
  /// that is still coming, and the page transition itself.
  Widget _slot(int index, Widget child) => child;

  /// The shop's own numbers. One address or none, because the API keeps one;
  /// the order count from the same provider the Orders screen reads.
  Future<void> _loadFromShop() async {
    try {
      final orders = await ref.read(shopOrdersProvider.future);
      if (!mounted) return;
      setState(() => _orders = orders.length);
    } on Object catch (_) {
      if (mounted) setState(() => _noOrders = true);
    }
    try {
      final address = await ref.read(addressProvider.future);
      if (!mounted) return;
      setState(() => _addresses = address == null ? 0 : 1);
    } on Object catch (_) {
      if (mounted) setState(() => _noAddresses = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final user = auth?.user;
    final shop = ref.watch(apiSessionProvider);
    // The app knows the person and the shop does not: a session that ended, or
    // a sign-in that never reached the shop. Either way the shop's numbers are
    // not zero, they are unknown, and the screen says which.
    final bool shopGone = shop == null && user != null;
    final favourites = ref.watch(favouritesProvider);
    final saved = favourites.restaurants.length + favourites.products.length;
    // The shop account is the one that owns the orders, the address and the
    // basket, so its name and address lead. Firebase fills in only for a
    // GitHub sign-in that has not reached the shop yet.
    final shopName = shop?.displayName.trim();
    final name = (shopName != null && shopName.isNotEmpty)
        ? shopName
        : user?.displayName?.trim();
    final email = shop?.email ?? user?.email ?? '';
    final display = (name != null && name.isNotEmpty)
        ? name
        : (email.isNotEmpty ? email : 'Signed in');

    return SafeArea(
      bottom: false,
      child: ListView(
        // The capsule floats over the page, so the foot needs its clearance or
        // the last control - Log out - comes to rest behind the bar.
        padding: const EdgeInsets.fromLTRB(
          20,
          12,
          20,
          26 + AppBottomNav.clearance,
        ),
        children: <Widget>[
          _slot(
            0,
            PageTitle(
              title: 'Profile',
              style: AppTextStyles.display.copyWith(color: AppColors.inkSoft),
              trailing: PressScale(
                onTap: () => context.go(AppRoutes.settings),
                child: Container(
                  width: 42,
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(OtlobRadius.field),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: const Icon(
                    Icons.settings_outlined,
                    size: 20,
                    color: AppColors.inkSoft,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          _slot(
            1,
            (user == null && shop == null)
                ? const _SignedOutCard()
                : ProfileHeaderCard(
                    name: display,
                    email: email,
                    onEdit: () => _comingSoon('Editing your profile'),
                  ),
          ),
          const SizedBox(height: 16),
          _slot(
            2,
            Row(
              children: <Widget>[
                Expanded(
                  child: _StatTile(
                    label: 'Orders',
                    value: _orders,
                    unknown: _noOrders || shopGone,
                    icon: Icons.receipt_long_outlined,
                    icon3d: 'receipt',
                    tint: AppColors.tintPeach,
                    accent: AppColors.primaryStrong,
                    onTap: () => context.go(AppRoutes.orders),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatTile(
                    label: 'Saved',
                    value: saved,
                    icon: Icons.favorite_border_rounded,
                    icon3d: 'heart',
                    tint: AppColors.tintRose,
                    accent: AppColors.primaryStrong,
                    onTap: () => context.go(AppRoutes.favourites),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatTile(
                    label: 'Addresses',
                    value: _addresses,
                    unknown: _noAddresses || shopGone,
                    icon: Icons.place_outlined,
                    icon3d: 'pin',
                    tint: AppColors.tintBlue,
                    accent: AppColors.ink,
                    onTap: () => context.go(AppRoutes.addresses),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          if (shopGone) ...<Widget>[
            _slot(
              2,
              ShopSessionNotice(
                onSignIn: () => context.go(AppRoutes.login),
              ),
            ),
            const SizedBox(height: 26),
          ],
          _slot(
            3,
            const SectionHeader(title: 'Account', eyebrow: true),
          ),
          const SizedBox(height: 12),
          _slot(
            3,
            MenuTile(
              icon: Icons.assignment_outlined,
              icon3d: 'receipt',
              emphasis: true,
              title: 'My Orders',
              subtitle: 'View your order history',
              onTap: () => context.go(AppRoutes.orders),
            ),
          ),
          const SizedBox(height: 12),
          _slot(
            4,
            MenuTile(
              icon: Icons.place_outlined,
              icon3d: 'pin',
              title: 'My Address',
              subtitle: 'Manage saved addresses',
              onTap: () => context.go(AppRoutes.addresses),
            ),
          ),
          const SizedBox(height: 24),
          _slot(
            5,
            const SectionHeader(title: 'More', eyebrow: true),
          ),
          const SizedBox(height: 12),
          _slot(
            5,
            MenuTile(
              icon: Icons.settings_outlined,
              icon3d: 'gear',
              title: 'Settings',
              subtitle: 'App preferences',
              onTap: () => context.go(AppRoutes.settings),
            ),
          ),
          const SizedBox(height: 12),
          _slot(
            6,
            MenuTile(
              icon: Icons.help,
              icon3d: 'help',
              title: 'Help & Support',
              subtitle: 'Get help or contact us',
              onTap: () => context.go(AppRoutes.support),
            ),
          ),
          const SizedBox(height: 34),
          _slot(
            7,
            const Center(
              // The mark alone, not the lockup: at this size the wordmark is
              // below the size its own spec says it survives at.
              child: Opacity(
                opacity: 0.45,
                child: MgMark(size: 26, tone: MgTone.monoInk),
              ),
            ),
          ),
          const SizedBox(height: 26),
          if (user != null)
            _slot(
              7,
              PrimaryButton(
                label: 'Log out',
                icon: Icons.logout_rounded,
                tone: ButtonTone.soft,
                radius: 18,
                onPressed: _logOut,
              ),
            ),
        ],
      ),
    );
  }
}

/// One of the three numbers at the top: what it counts, and where it leads.
///
/// It is a pastel tile rather than a row of text because the number is the
/// point: the eye should be able to read "3 orders" without reading.
class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.icon, required this.tint, required this.accent, required this.onTap, this.unknown = false,
    this.icon3d,
  });

  final String label;

  /// Null while the number is still being fetched: a shimmer, not a zero.
  final int? value;

  /// The number is not knowable here: a dash, not a shimmer that never ends.
  final bool unknown;
  final IconData icon;

  /// The rendered icon that sits on the tile when there is one.
  final String? icon3d;

  final Color tint;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        decoration: BoxDecoration(
          color: tint,
          borderRadius: BorderRadius.circular(OtlobRadius.card),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (icon3d == null) Container(
                    width: 30,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.surface.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(OtlobRadius.md),
                    ),
                    child: Icon(icon, size: 17, color: accent),
                  ) else Icon3D(icon3d!, size: 32),
            const SizedBox(height: 10),
            SizedBox(
              height: 26,
              // Unknown wins over the number. A count that arrived from a shop
              // session that had already died is an empty list, not a measured
              // zero: printing "0 Orders" under a notice that says the session
              // ended tells a person his history is gone.
              child: (value == null || unknown)
                  ? Align(
                      alignment: Alignment.centerLeft,
                      child: unknown
                          ? Text(
                              '-',
                              style: AppTextStyles.section.copyWith(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: AppColors.muted,
                              ),
                            )
                          : const ShimmerBlock(
                              width: 26,
                              height: 16,
                              radius: 6,
                            ),
                    )
                  : Text(
                      '$value',
                      style: AppTextStyles.section.copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.meta.copyWith(
                fontSize: 11.5,
                color: AppColors.inkSoft,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What the profile shows a visitor who is not signed in: an invitation, no
/// identity, nothing that could be mistaken for someone else's account.
class _SignedOutCard extends StatelessWidget {
  const _SignedOutCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(OtlobRadius.card),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: AppColors.primaryTint,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person_outline_rounded,
                  size: 22,
                  color: AppColors.primaryStrong,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'You are not signed in',
                      style: AppTextStyles.cardTitle.copyWith(fontSize: 15),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Sign in to keep your orders and addresses.',
                      style: AppTextStyles.meta.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          PrimaryButton(
            label: 'Sign in',
            icon: Icons.login_rounded,
            radius: 14,
            onPressed: () => context.push(AppRoutes.login),
          ),
        ],
      ),
    );
  }
}
