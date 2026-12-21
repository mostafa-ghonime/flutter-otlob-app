import 'package:go_router/go_router.dart';
import 'package:otlob_app/design_system/brand/logo.dart';
import 'package:otlob_app/design_system/brand/mg_mark.dart';
import 'package:otlob_app/design_system/components/focus_ring.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/widgets/primary_button.dart';
import 'package:otlob_app/widgets/staggered_column.dart';
import 'package:material_ui/material_ui.dart';

/// Three page introduction. Skip and Get Started both land on the login
/// screen, which is the only way into the app.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const List<_OnboardingPageData> _pages = <_OnboardingPageData>[
    _OnboardingPageData(
      icon: Icons.local_cafe_rounded,
      title: 'Your favorite coffee,\ndelivered fast',
      body:
          'Fresh from the roastery. Order ahead and have it delivered straight to your door in Cairo.',
    ),
    _OnboardingPageData(
      icon: Icons.local_offer_rounded,
      title: 'Browse brands &\ncategories you love',
      body:
          'Explore curated collections, from local roasteries to famous names - find your favorite in seconds.',
    ),
    _OnboardingPageData(
      icon: Icons.celebration_rounded,
      title: 'Ready when\nyou are',
      body:
          'Order ahead from the brands you already know, and have it brought to your door.',
    ),
  ];

  final PageController _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _finish() {
    context.go(AppRoutes.login);
  }

  void _next() {
    if (_index == _pages.length - 1) {
      _finish();
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _index == _pages.length - 1;
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 12, 0),
              child: Row(
                children: <Widget>[
                  // One app, one mark: the header used to spell the name in
                  // text, so the first screen a person sees carried a second
                  // brand that the rest of the app never used.
                  const OtlobLogoArrival(
                    size: LogoSize.appBar,
                    clearSpace: false,
                    loop: false,
                    length: MarkArrivalLength.inline,
                  ),
                  const Spacer(),
                  FocusHalo(
                    radius: 10,
                    child: TextButton(
                      onPressed: _finish,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.muted,
                      ),
                      child: Text(
                        'Skip',
                        style: AppTextStyles.meta.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (index) => setState(() => _index = index),
                itemBuilder: (context, index) {
                  final page = _pages[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 26),
                    // Each page arrives as it comes in, the illustration
                    // first. Row 158. The page scrolls when it has to: at 200%
                    // text the words alone are taller than the screen, and a
                    // Column that cannot scroll clipped 660 pixels of them.
                    child: SingleChildScrollView(
                      child: StaggeredColumn(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Container(
                            height: 230,
                            decoration: BoxDecoration(
                              color: AppColors.primaryTint,
                              borderRadius: BorderRadius.circular(28),
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              page.icon,
                              size: 84,
                              color: AppColors.primaryStrong.withValues(
                                alpha: 0.8,
                              ),
                            ),
                          ),
                          const SizedBox(height: 30),
                          Text(
                            page.title,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.display.copyWith(
                              fontSize: 26,
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            page.body,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.mutedBlue,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(26, 10, 26, 20),
              child: Column(
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      for (int i = 0; i < _pages.length; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: i == _index ? 20 : 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: i == _index
                                ? AppColors.primary
                                : AppColors.line,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  PrimaryButton(
                    label: isLast ? 'Get Started' : 'Next',
                    onPressed: _next,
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

class _OnboardingPageData {
  const _OnboardingPageData({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;
}
