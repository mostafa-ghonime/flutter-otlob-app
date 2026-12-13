import 'package:flutter/material.dart';

import '../../app.dart';
import '../../data/catalog.dart';
import '../../routes.dart';
import '../../services/app_services.dart';
import '../../services/auth_service.dart';
import '../../theme/app_colors.dart';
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
          const PageTitle(title: 'Profile'),
          const SizedBox(height: 18),
          Builder(
            builder: (BuildContext context) {
              final AuthService? auth = AuthScope.maybeOf(context);
              return ProfileHeaderCard(
                name: auth?.user?.displayName ?? Catalog.userName,
                email: auth?.user?.email ?? Catalog.userEmail,
                onEdit: () => _comingSoon(context, 'Editing your profile'),
              );
            },
          ),
          const SizedBox(height: 18),
          MenuTile(
            icon: Icons.receipt_long_outlined,
            title: 'My Orders',
            subtitle: 'View your order history',
            tint: 0,
            iconColor: AppColors.primary,
            onTap: () => Navigator.of(context).pushReplacementNamed(AppRoutes.orders),
          ),
          const SizedBox(height: 10),
          MenuTile(
            icon: Icons.place_outlined,
            title: 'My Address',
            subtitle: 'Manage saved addresses',
            tint: 3,
            iconColor: const Color(0xFF2563EB),
            onTap: () => _comingSoon(context, 'Saved addresses'),
          ),
          const SizedBox(height: 10),
          MenuTile(
            icon: Icons.settings_outlined,
            title: 'Settings',
            subtitle: 'App preferences',
            tint: 4,
            iconColor: AppColors.success,
            onTap: () => _comingSoon(context, 'Settings'),
          ),
          const SizedBox(height: 10),
          MenuTile(
            icon: Icons.headset_mic_outlined,
            title: 'Help & Support',
            subtitle: 'Get help or contact us',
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
        ],
      ),
    );
  }
}
