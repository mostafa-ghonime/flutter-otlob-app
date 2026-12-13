import 'package:flutter/material.dart';

import '../../app.dart';
import '../../data/catalog.dart';
import '../../models/app_user.dart';
import '../../routes.dart';
import '../../services/app_services.dart';
import '../../services/auth_service.dart';
import '../../theme/app_colors.dart';
import '../../motion/app_motion.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/fade_slide_in.dart';
import '../../widgets/menu_tile.dart';
import '../../widgets/page_title.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/profile_header_card.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _comingSoon(BuildContext context, String label) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$label is not part of this build.')));
  }

  void _logOut(BuildContext context) {
    CartScope.of(context).clear();
    AppServices.auth?.signOut();
    Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.login, (Route<dynamic> route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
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
              builder: (BuildContext context) {
                final AuthService? auth = AuthScope.maybeOf(context);
                final AppUser? user = auth?.user;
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
            child: MenuTile(
              icon: Icons.assignment_outlined,
              title: 'My Orders',
              subtitle: 'View your order history',
              tint: const Color(0xFFEDF5FF),
              iconColor: const Color(0xFF3880F6),
              onTap: () => Navigator.of(context).pushReplacementNamed(AppRoutes.orders),
            ),
          ),
          const SizedBox(height: 12),
          FadeSlideIn(
            delay: AppMotion.staggerAt(3),
            child: MenuTile(
              icon: Icons.place_outlined,
              title: 'My Address',
              subtitle: 'Manage saved addresses',
              tint: const Color(0xFFFDF2F8),
              iconColor: const Color(0xFFEC4899),
              onTap: () => Navigator.of(context).pushNamed(AppRoutes.addresses),
            ),
          ),
          const SizedBox(height: 12),
          FadeSlideIn(
            delay: AppMotion.staggerAt(4),
            child: MenuTile(
              icon: Icons.settings_outlined,
              title: 'Settings',
              subtitle: 'App preferences',
              tint: const Color(0xFFF5F3FF),
              iconColor: const Color(0xFF8B5CF6),
              onTap: () => Navigator.of(context).pushNamed(AppRoutes.settings),
            ),
          ),
          const SizedBox(height: 12),
          FadeSlideIn(
            delay: AppMotion.staggerAt(5),
            child: MenuTile(
              icon: Icons.help,
              title: 'Help & Support',
              subtitle: 'Get help or contact us',
              tint: const Color(0xFFFFF0F0),
              iconColor: const Color(0xFFF04438),
              onTap: () => Navigator.of(context).pushNamed(AppRoutes.support),
            ),
          ),
          const SizedBox(height: 31),
          if (AuthScope.maybeOf(context)?.user != null)
          FadeSlideIn(
            delay: AppMotion.staggerAt(6),
            child: PrimaryButton(
              label: 'Log out',
              icon: Icons.logout_rounded,
              tone: ButtonTone.soft,
              radius: 18,
              onPressed: () => _logOut(context),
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
        borderRadius: BorderRadius.circular(18),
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
                child: const Icon(Icons.person_outline_rounded,
                    size: 22, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('You are not signed in',
                        style: AppTextStyles.cardTitle.copyWith(fontSize: 15)),
                    const SizedBox(height: 2),
                    Text('Sign in to keep your orders and addresses.',
                        style: AppTextStyles.meta.copyWith(fontSize: 12)),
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
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.login),
          ),
        ],
      ),
    );
  }
}
