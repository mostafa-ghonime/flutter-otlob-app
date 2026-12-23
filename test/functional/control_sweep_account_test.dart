import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/screens/auth/login_screen.dart';
import 'package:otlob_app/screens/gallery/component_gallery_screen.dart';
import 'package:otlob_app/screens/onboarding/onboarding_screen.dart';
import 'package:otlob_app/screens/profile/addresses_screen.dart';
import 'package:otlob_app/screens/profile/help_support_screen.dart';

import '../support/control_sweep.dart';

/// The control sweep, third five screens: the door, the address book and the
/// gallery every control in the app is drawn in.
void main() {
  controlSweepGroup(<String, Widget Function()>{
    'addresses': () => const AddressesScreen(),
    'help': () => const HelpSupportScreen(),
    'login': () => const LoginScreen(),
    'onboarding': () => const OnboardingScreen(),
    'gallery': () => const ComponentGalleryScreen(),
  });
}
