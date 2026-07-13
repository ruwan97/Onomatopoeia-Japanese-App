import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:onomatopoeia_app/core/themes/theme_provider.dart';
import 'package:onomatopoeia_app/data/models/onomatopoeia_model.dart';
import 'package:onomatopoeia_app/data/models/user_model.dart';
import 'package:onomatopoeia_app/data/models/achievement_model.dart';
import 'package:onomatopoeia_app/data/providers/onomatopoeia_provider.dart';
import 'package:onomatopoeia_app/data/providers/user_provider.dart';
import 'package:onomatopoeia_app/services/audio_service.dart';
import 'package:onomatopoeia_app/services/navigation_service.dart';
import 'package:onomatopoeia_app/app.dart';
import 'package:logger/logger.dart';

void main() async {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    // Setup Logger
    final logger = Logger(
      printer: PrettyPrinter(methodCount: 0),
    );

    // Global Flutter Error handling
    FlutterError.onError = (FlutterErrorDetails details) {
      FlutterError.presentError(details);
      logger.e("Flutter Error: ${details.exception}", error: details.exception, stackTrace: details.stack);
    };

    // Global Asynchronous Error handling
    PlatformDispatcher.instance.onError = (error, stack) {
      logger.e("Platform Error: $error", error: error, stackTrace: stack);
      return true;
    };

    // Initialize Hive
    await Hive.initFlutter();

    // Register adapters
    Hive.registerAdapter(OnomatopoeiaAdapter());
    Hive.registerAdapter(UserAdapter());
    Hive.registerAdapter(AchievementAdapter());
    Hive.registerAdapter(AchievementTypeAdapter());

    // Open boxes
    await Hive.openBox<Onomatopoeia>('onomatopoeia_box');
    await Hive.openBox<User>('user_box');
    await Hive.openBox('settings_box');
    await Hive.openBox<Achievement>('achievements_box');

    runApp(const MyApp());
  }, (error, stack) {
    debugPrint("Uncaught error: $error");
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => OnomatopoeiaProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        Provider(create: (_) => AudioService()),
        Provider(create: (_) => NavigationService()),
      ],
      child: const OnomatopoeiaApp(),
    );
  }
}
