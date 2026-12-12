import 'package:flutter/material.dart';

import '../../app.dart';
import '../../data/catalog.dart';
import '../../routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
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
    Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.login, (Route<dynamic> route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
        children: <Widget>[
          const PageTitle(title: 'Profile', subtitle: 'Manage your account'),
          const SizedBox(height: 18),
          ProfileHeaderCard(
            name: Catalog.userName,
            email: Catalog.userEmail,
            onEdit: () => _comingSoon(context, 'Editing your profile'),
          ),
          const SizedBox(height: 18),
          MenuTile(
            icon: Icons.receipt_long_outlined,
            title: 'My Orders',
            subtitle: 'Track a delivery or reorder',
            tint: 0,
            iconColor: AppColors.primary,
            onTap: () => Navigator.of(context).pushReplacementNamed(AppRoutes.orders),
          ),
          const SizedBox(height: 10),
          MenuTile(
            icon: Icons.place_outlined,
            title: 'My Address',
            subtitle: Catalog.userAddress,
            tint: 3,
            iconColor: const Color(0xFF2563EB),
            onTap: () => _comingSoon(context, 'Saved addresses'),
          ),
          const SizedBox(height: 10),
          MenuTile(
            icon: Icons.settings_outlined,
            title: 'Settings',
            subtitle: 'Notifications, language, payments',
            tint: 4,
            iconColor: AppColors.success,
            onTap: () => _comingSoon(context, 'Settings'),
          ),
          const SizedBox(height: 10),
          MenuTile(
            icon: Icons.headset_mic_outlined,
            title: 'Help & Support',
            subtitle: 'Chat with us, or read the FAQ',
            tint: 2,
            iconColor: const Color(0xFF7C3AED),
            onTap: () => _comingSoon(context, 'Support'),
          ),
          const SizedBox(height: 20),
          PrimaryButton(
            label: 'Log out',
            icon: Icons.logout_rounded,
            tone: ButtonTone.soft,
            onPressed: () => _logOut(context),
          ),
          const SizedBox(height: 14),
          Text(
            'OTLOB 1.0.0 · Built from the Figma design',
            textAlign: TextAlign.center,
            style: AppTextStyles.meta.copyWith(fontSize: 11),
          ),
        ],
      ),
    );
  }
}
