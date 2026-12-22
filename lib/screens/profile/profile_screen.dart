import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/motion/app_motion.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/state/auth_providers.dart';
import 'package:otlob_app/state/cart_providers.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/widgets/app_bottom_nav.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/widgets/otlob_snack.dart';
import 'package:otlob_app/widgets/fade_slide_in.dart';
import 'package:otlob_app/widgets/menu_tile.dart';
import 'package:otlob_app/widgets/page_title.dart';
import 'package:otlob_app/widgets/primary_button.dart';
import 'package:otlob_app/widgets/profile_header_card.dart';
import 'package:otlob_app/widgets/section_header.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  void _comingSoon(BuildContext context, String label) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(OtlobSnack.message('$label is not part of this build.'));
  }

  void _logOut(BuildContext context, WidgetRef ref) {
    ref.read(cartProvider).clear();
    unawaited(ref.read(authProvider)?.signOut());
    // The app navigates with the router, not with named routes on a
    // Navigator: there is no onGenerateRoute in this app, so pushNamed threw
    // and signing out went nowhere at all.
    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SafeArea(
      bottom: false,
      child: ListView(
        // The capsule floats over the page, so the foot needs its clearance or
        // the last control - Log out - comes to rest behind the bar. Caught in
        // a capture of the screen: the row was half hidden under the capsule.
        padding: const EdgeInsets.fromLTRB(
          20,
          16,
          20,
          26 + AppBottomNav.clearance,
        ),
        children: <Widget>[
          FadeSlideIn(
            delay: AppMotion.staggerAt(0),
            child: PageTitle(
              title: 'Profile',
              style: AppTextStyles.display.copyWith(color: AppColors.inkSoft),
            ),
          ),
          const SizedBox(height: 28),
          FadeSlideIn(
            delay: AppMotion.staggerAt(1),
            child: Builder(
              builder: (context) {
                final auth = ref.watch(authProvider);
                final user = auth?.user;
                // Signed out, the page must not wear someone else's identity.
                // It asks the visitor to sign in instead. Row 145.
                if (user == null) {
                  return const _SignedOutCard();
                }
                return ProfileHeaderCard(
                  name: user.displayName?.trim().isNotEmpty == true
                      ? user.displayName!.trim()
                      : (user.email ?? 'Signed in'),
                  email: user.email ?? '',
                  onEdit: () => _comingSoon(context, 'Editing your profile'),
                );
              },
            ),
          ),
          const SizedBox(height: 28),
          FadeSlideIn(
            delay: AppMotion.staggerAt(2),
            child: const SectionHeader(title: 'Account', eyebrow: true),
          ),
          const SizedBox(height: 12),
          FadeSlideIn(
            delay: AppMotion.staggerAt(2),
            child: MenuTile(
              icon: Icons.assignment_outlined,
              emphasis: true,
              title: 'My Orders',
              subtitle: 'View your order history',
              onTap: () => context.go(AppRoutes.orders),
            ),
          ),
          const SizedBox(height: 12),
          FadeSlideIn(
            delay: AppMotion.staggerAt(3),
            child: MenuTile(
              icon: Icons.favorite_border_rounded,
              title: 'Favourites',
              subtitle: 'Saved restaurants and dishes',
              onTap: () => context.push(AppRoutes.favourites),
            ),
          ),
          const SizedBox(height: 12),
          FadeSlideIn(
            delay: AppMotion.staggerAt(3),
            child: MenuTile(
              icon: Icons.place_outlined,
              title: 'My Address',
              subtitle: 'Manage saved addresses',
              onTap: () => context.push(AppRoutes.addresses),
            ),
          ),
          const SizedBox(height: 24),
          FadeSlideIn(
            delay: AppMotion.staggerAt(4),
            child: const SectionHeader(title: 'More', eyebrow: true),
          ),
          const SizedBox(height: 12),
          FadeSlideIn(
            delay: AppMotion.staggerAt(4),
            child: MenuTile(
              icon: Icons.settings_outlined,
              title: 'Settings',
              subtitle: 'App preferences',
              onTap: () => context.push(AppRoutes.settings),
            ),
          ),
          const SizedBox(height: 12),
          FadeSlideIn(
            delay: AppMotion.staggerAt(5),
            child: MenuTile(
              icon: Icons.help,
              title: 'Help & Support',
              subtitle: 'Get help or contact us',
              onTap: () => context.push(AppRoutes.support),
            ),
          ),
          const SizedBox(height: 36),
          FadeSlideIn(
            delay: AppMotion.staggerAt(7),
            child: const Center(
              // The mark alone, not the lockup: at this size the wordmark is
              // below the size its own spec says it survives at, and a
              // half-legible OTLOB under a legible MG reads as a mistake.
              child: Opacity(
                opacity: 0.45,
                child: MgMark(size: 26, tone: MgTone.monoInk),
              ),
            ),
          ),
          const SizedBox(height: 31),
          if (ref.watch(authProvider)?.user != null)
            FadeSlideIn(
              delay: AppMotion.staggerAt(6),
              child: PrimaryButton(
                label: 'Log out',
                icon: Icons.logout_rounded,
                tone: ButtonTone.soft,
                radius: 18,
                onPressed: () => _logOut(context, ref),
              ),
            ),
        ],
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
        borderRadius: BorderRadius.circular(OtlobRadius.xl),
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
