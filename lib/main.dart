import 'package:airotrack_courier/views/splash_view.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'utils/app_colors.dart';
import 'controllers/app_lifecycle_controller.dart';

void main() async {
  // Keep request and user details out of the phone's log in release builds
  if (kReleaseMode) {
    debugPrint = (String? message, {int? wrapWidth}) {};
  }
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Hive.initFlutter();
    await Hive.openBox('userBox');
  } catch (e) {
    debugPrint("Hive initialization error: $e");
  }
  // Initialize AppLifecycleController
  Get.put(AppLifecycleController(), permanent: true);
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AirTrack Courier',
      theme: ThemeData(primaryColor: AppColors.primaryBlue, useMaterial3: true),
      home: const SplashView(),
    );
  }
}
