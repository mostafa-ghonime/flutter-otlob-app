import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/services/app_services.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';

/// The one line the app says when it is running on the bundled menu.
///
/// Nothing appears for the first two seconds. A fast connection starts Firebase
/// well inside that, and a person should never be told about a network that is
/// working. After the two seconds it says what is happening: still connecting,
/// or connected to nothing and running on the bundled catalog.
class ServicesBanner extends StatefulWidget {
  const ServicesBanner({required this.child, super.key});

  final Widget child;

  @override
  State<ServicesBanner> createState() => _ServicesBannerState();
}

class _ServicesBannerState extends State<ServicesBanner> {
  static const Duration _grace = Duration(seconds: 2);

  Timer? _timer;
  bool _graceOver = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(_grace, () {
      if (mounted) {
        setState(() => _graceOver = true);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: AppServices.ready,
      builder: (context, ready, child) {
        final show = _graceOver && AppServices.offline;
        return Column(
          children: <Widget>[
            if (show)
              Material(
                color: AppColors.ink,
                child: SafeArea(
                  bottom: false,
                  child: SizedBox(
                    width: double.infinity,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Text(
                        ready
                            ? 'No connection. Showing the bundled menu.'
                            : 'Connecting\u2026',
                        style: AppTextStyles.meta.copyWith(color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ),
            Expanded(child: child ?? const SizedBox.shrink()),
          ],
        );
      },
      child: widget.child,
    );
  }
}
