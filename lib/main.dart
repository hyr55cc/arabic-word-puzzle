import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app.dart';
import 'core/constants/app_constants.dart';
import 'firebase/firebase_bootstrap.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations(<DeviceOrientation>[
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
    ),
  );
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  await Hive.initFlutter();
  await Future.wait(<Future<Box<dynamic>>>[
    Hive.openBox<dynamic>(AppConstants.settingsBox),
    Hive.openBox<dynamic>(AppConstants.progressBox),
    Hive.openBox<dynamic>(AppConstants.statsBox),
  ]);

  // Firebase is optional: the game is fully playable offline. Sync activates
  // automatically once the developer adds platform configuration files.
  await FirebaseBootstrap.initialize();

  runApp(const ProviderScope(child: ArabicWordPuzzleApp()));
}
