
import 'package:device_preview/device_preview.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

import 'package:my_app/config/app_colors.dart';
import 'package:my_app/notification/notification_manager.dart';
import 'package:my_app/routes/app_screens.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Initialize Firebase
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }

    debugPrint('Firebase initialized successfully.');
  } catch (e, stackTrace) {
    debugPrint('Firebase initialization error: $e');
    debugPrintStack(stackTrace: stackTrace);
  }

  // 2. Initialize Notification on ALL platforms
  // Important: Do not exclude Web.
  try {
    await NotificationManager.initialize();

    debugPrint('Notification initialization completed.');
  } catch (e, stackTrace) {
    debugPrint('Notification initialization error: $e');
    debugPrintStack(stackTrace: stackTrace);
  }

  // 3. Configure EasyLoading
  loadingConfig();

  // 4. Run application
  runApp(
    DevicePreview(
      enabled: !kReleaseMode,
      builder: (context) => const MyApp(),
    ),
  );
}

// ============================================================
// EASY LOADING CONFIGURATION
// ============================================================

void loadingConfig() {
  EasyLoading.instance
    ..displayDuration = const Duration(milliseconds: 2000)
    ..indicatorType = EasyLoadingIndicatorType.fadingCircle
    ..loadingStyle = EasyLoadingStyle.custom
    ..indicatorSize = 45.0
    ..radius = 10.0
    ..progressColor = AppColors.white
    ..backgroundColor = AppColors.bgColor
    ..indicatorColor = AppColors.white
    ..textColor = AppColors.white
    ..maskColor = AppColors.bgColor
    ..userInteractions = true
    ..dismissOnTap = false;
}

// ============================================================
// MY APP
// ============================================================

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,

      // Device Preview
      useInheritedMediaQuery: true,
      locale: DevicePreview.locale(context),

      // Theme
      theme: ThemeData.light().copyWith(
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.bgColor,
          titleTextStyle: TextStyle(
            color: AppColors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
          systemOverlayStyle: SystemUiOverlayStyle.light,
          iconTheme: IconThemeData(
            color: AppColors.white,
          ),
        ),
      ),

      // Navigation
      initialRoute: AppScreens.home,
      getPages: AppScreens.routes,

      // Builders
      builder: (context, child) {
        final previewChild = DevicePreview.appBuilder(
          context,
          child,
        );

        return EasyLoading.init()(
          context,
          previewChild,
        );
      },
    );
  }
}
