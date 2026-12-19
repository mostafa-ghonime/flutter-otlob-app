import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/components/focus_ring.dart';
import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';

class ProfileHeaderCard extends StatelessWidget {
  const ProfileHeaderCard({
    required this.name,
    required this.email,
    required this.onEdit,
    super.key,
  });

  final String name;
  final String email;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(OtlobRadius.card),
      child: ColoredBox(
        color: AppColors.primary,
        child: Stack(
          children: <Widget>[
            // The mark, as a watermark bleeding off the right edge where the
            // frame drew a plain lighter circle: the same space, carrying the
            // brand instead of a shape with no meaning.
            // Inside the card, not bleeding past its edge: the card clips to a
            // 20 point radius, and a mark pushed off the edge was cut by that
            // clip at an angle the design never chose.
            const Positioned(
              right: 8,
              top: 4,
              child: Opacity(
                opacity: 0.16,
                child: OtlobLogo(
                  size: LogoSize.watermark,
                  surface: LogoSurface.coral,
                  clearSpace: false,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 25),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: AppColors.onPrimary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(OtlobRadius.field),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      name.substring(0, 1),
                      style: AppTextStyles.section.copyWith(
                        color: AppColors.onPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          name,
                          style: AppTextStyles.cardTitle.copyWith(
                            color: AppColors.onPrimary,
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          email,
                          style: AppTextStyles.meta.copyWith(
                            color: AppColors.onPrimary.withValues(alpha: 0.78),
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: 'Edit profile',
                    child: FocusRing(
                      onTap: onEdit,
                      shape: BoxShape.circle,
                      gap: 2,
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: AppColors.onPrimary.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.edit_outlined,
                          size: 19,
                          color: AppColors.onPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
