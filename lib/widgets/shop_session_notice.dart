import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';

/// The one notice for a shop session that ended.
///
/// The app's account and the shop's account are two sessions. When the shop
/// stops accepting the token the app is carrying, the numbers behind the shop
/// are unknown rather than zero, and every screen that would have shown them
/// says so with this card and offers the way back in. One composition, because
/// the same sentence on three screens must not drift into three sentences.
class ShopSessionNotice extends StatelessWidget {
  const ShopSessionNotice({required this.onSignIn, super.key});

  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Icon(
                Icons.lock_outline_rounded,
                size: 20,
                color: AppColors.muted,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      'Your shop session ended',
                      style: AppTextStyles.cardTitle,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Sign in again to see your orders, your address and what '
                      'you saved.',
                      style: AppTextStyles.meta.copyWith(
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: onSignIn,
              child: const Text('Sign in'),
            ),
          ),
        ],
      ),
    );
  }
}
