import 'dart:async';

import 'package:flutter/material.dart';

import 'app.dart';
import 'services/app_services.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Firebase starts before the first frame, but never holds the demo hostage:
  // if it has not answered in five seconds the app opens on the bundled
  // catalog and says so, instead of showing a blank page.
  await AppServices.initialize().timeout(
    const Duration(seconds: 5),
    onTimeout: () {},
  );
  runApp(const OtlobApp());
}
