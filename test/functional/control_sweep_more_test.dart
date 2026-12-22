import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/screens/auth/login_screen.dart';
import 'package:otlob_app/screens/gallery/component_gallery_screen.dart';
import 'package:otlob_app/screens/onboarding/onboarding_screen.dart';
import 'package:otlob_app/screens/profile/addresses_screen.dart';
import 'package:otlob_app/screens/profile/help_support_screen.dart';

import '../support/control_sweep.dart';

/// The third file of the control sweep. See control_sweep_test.dart.
void main() {
  controlSweepGroup(<String, Widget Function()>{
    'addresses': () => const AddressesScreen(),
    'help': () => const HelpSupportScreen(),
    'login': () => const LoginScreen(),
    'onboarding': () => const OnboardingScreen(),
    'gallery': () => const ComponentGalleryScreen(),
  });
}
