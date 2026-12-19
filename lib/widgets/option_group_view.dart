import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/tokens/radius.dart';
import 'package:otlob_app/models/option_group.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';

/// A required choice group on the product page, drawn as radio rows.
class OptionGroupView extends StatelessWidget {
  const OptionGroupView({
    required this.group,
    required this.selectedOptionId,
    required this.onSelected,
    super.key,
  });

  final OptionGroup group;
  final String selectedOptionId;
  final ValueChanged<ProductOption> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Flexible(
              child: Text(
                group.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.cardTitle,
              ),
            ),
            const SizedBox(width: 8),
            if (group.chipLabel != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(OtlobRadius.card),
                ),
                child: Text(
                  group.chipLabel!,
                  style: AppTextStyles.meta.copyWith(
                    fontSize: 9.5,
                    color: AppColors.primaryStrong,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        if (group.subtitle != null) ...<Widget>[
          const SizedBox(height: 2),
          Text(
            group.subtitle!,
            style: AppTextStyles.meta.copyWith(fontSize: 11),
          ),
        ],
        const SizedBox(height: 8),
        for (final ProductOption option in group.options)
          GestureDetector(
            onTap: () => onSelected(option),
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: option.id == selectedOptionId
                            ? AppColors.primary
                            : AppColors.line,
                        width: option.id == selectedOptionId ? 6 : 1.5,
                      ),
                      color: AppColors.surface,
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Row(
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            option.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.ink,
                              fontWeight: option.id == selectedOptionId
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                          ),
                        ),
                        if (option.note != null) ...<Widget>[
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              option.note!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.meta.copyWith(
                                fontSize: 10.5,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 60,
                    child: Text(
                      option.priceLabel,
                      textAlign: TextAlign.right,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.meta.copyWith(
                        fontSize: 11.5,
                        color: option.extraPrice == 0
                            ? AppColors.muted
                            : AppColors.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
