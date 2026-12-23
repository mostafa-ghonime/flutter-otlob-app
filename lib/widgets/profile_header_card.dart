import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/widgets/press_scale.dart';

/// The person's own card: the one surface on the page that wears ink.
///
/// Every other block on the profile is paper with a pastel wash. This one is
/// the identity, so it is the darkest thing on the screen, the coral route runs
/// along its foot the way it runs through the mark, and the mark itself sits in
/// the corner as a watermark instead of a shape with no meaning.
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
    final initial = name.trim().isEmpty
        ? '?'
        : name.trim().characters.first.toUpperCase();
    return ClipRRect(
      borderRadius: BorderRadius.circular(OtlobRadius.card),
      child: DecoratedBox(
        decoration: const BoxDecoration(color: AppColors.ink),
        child: Stack(
          children: <Widget>[
            // The warm light the splash arrives in, carried onto the card, so
            // the identity block belongs to the same room as the opening.
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(0.85, -0.9),
                    radius: 0.9,
                    colors: <Color>[Color(0x59FF6B4A), Color(0x00FF6B4A)],
                  ),
                ),
              ),
            ),
            // No watermark behind the identity: at this size the mark sat
            // exactly where the Edit pill lands, and two things claiming the
            // same corner read as a collision. The card carries the brand the
            // way the mark itself does - the coral route along its foot, out
            // to its dot.
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Container(
                        width: 56,
                        height: 56,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: MgColors.cream.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(OtlobRadius.field),
                          border: Border.all(
                            color: MgColors.cream.withValues(alpha: 0.18),
                          ),
                        ),
                        child: Text(
                          initial,
                          style: AppTextStyles.section.copyWith(
                            color: MgColors.cream,
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.cardTitle.copyWith(
                                color: MgColors.cream,
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (email.isNotEmpty) ...<Widget>[
                              const SizedBox(height: 3),
                              // The whole address, always: scaled down to fit
                              // rather than cut in the middle of the domain,
                              // because a cut address reads as a bug and this
                              // is the one line that proves which account is
                              // open.
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  email,
                                  maxLines: 1,
                                  style: AppTextStyles.meta.copyWith(
                                    color: MgColors.cream.withValues(
                                      alpha: 0.72,
                                    ),
                                    fontSize: 12.5,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      _EditPill(onTap: onEdit),
                    ],
                  ),
                  const SizedBox(height: 18),
                  // The route, under the name: the mark's coral line running
                  // out of the card and ending on its dot.
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Container(
                          height: 3,
                          decoration: BoxDecoration(
                            color: MgColors.coral,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Container(
                        width: 9,
                        height: 9,
                        decoration: const BoxDecoration(
                          color: MgColors.coral,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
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

/// The one control on the card: quiet, because the card is the identity and
/// not a toolbar.
class _EditPill extends StatelessWidget {
  const _EditPill({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: MgColors.cream.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(OtlobRadius.pill),
          border: Border.all(
            color: MgColors.cream.withValues(alpha: 0.2),
          ),
        ),
        child: Text(
          'Edit',
          style: AppTextStyles.meta.copyWith(
            color: MgColors.cream,
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
