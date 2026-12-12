import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// The coral promo card on Home: title, subtitle, code and page dots.
class PromoBanner extends StatefulWidget {
  const PromoBanner({super.key});

  @override
  State<PromoBanner> createState() => _PromoBannerState();
}

class _PromoBannerState extends State<PromoBanner> {
  static const List<({String title, String subtitle, String code})> _slides =
      <({String title, String subtitle, String code})>[
    (title: 'Limited offer', subtitle: 'Free delivery on your first order', code: 'BITE10'),
    (title: 'Coffee o\'clock', subtitle: '20% off every Frappuccino before 11 AM', code: 'MORNING'),
    (title: 'Sweet weekend', subtitle: 'Buy one donut box, get one free', code: 'SWEET'),
  ];

  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final ({String title, String subtitle, String code}) slide = _slides[_index];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: <Color>[AppColors.primary, Color(0xFFFF7A4D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              slide.title,
              style: AppTextStyles.meta.copyWith(
                color: Colors.white,
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            slide.subtitle,
            style: AppTextStyles.section.copyWith(color: Colors.white, fontSize: 17, height: 1.3),
          ),
          const SizedBox(height: 8),
          Text(
            'Use code ${slide.code} at checkout',
            style: AppTextStyles.meta.copyWith(color: Colors.white.withValues(alpha: 0.9)),
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              for (int i = 0; i < _slides.length; i++)
                GestureDetector(
                  onTap: () => setState(() => _index = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: const EdgeInsets.only(right: 5),
                    width: i == _index ? 18 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: i == _index ? 1 : 0.5),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
