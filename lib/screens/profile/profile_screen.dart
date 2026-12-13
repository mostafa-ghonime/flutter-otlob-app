import 'package:flutter/material.dart';

import '../../app.dart';
import '../../data/catalog.dart';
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
                return ProfileHeaderCard(
                  name: auth?.user?.displayName ?? Catalog.userName,
                  email: auth?.user?.email ?? Catalog.userEmail,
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
