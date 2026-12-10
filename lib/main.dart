// import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:wosafe/theme.dart';
import 'package:wosafe/Dashboard/Dashboard.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wosafe/Onboarding/onboarding_screen.dart';

// List<CameraDescription> cameras;
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set orientation preferences
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]).then((_) {
    runApp(MyApp());
  });
}

class MyApp extends StatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'wosafe',
      theme: W.theme(),
      home: FutureBuilder(
        future: isAppOpeningForFirstTime(),
        builder: (context, AsyncSnapshot<bool> snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            // Show loading screen while checking first-time status
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (snap.hasData) {
            if (snap.data == true) {
              // App opened before - go to Dashboard
              return Dashboard();
            } else {
              // First time opening - show Onboarding
              return Onboarding();
            }
          } else {
            // Fallback to onboarding
            return Onboarding();
          }
        },
      ),
    );
  }

  Future<bool> isAppOpeningForFirstTime() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool result = prefs.getBool("appOpenedBefore") ?? false;
    if (!result) {
      prefs.setBool("appOpenedBefore", true);
    }
    return result;
  }
}

class HexColor extends Color {
  HexColor(final String hexColor) : super(_getColorFromHex(hexColor));

  static int _getColorFromHex(String hexColor) {
    hexColor = hexColor.toUpperCase().replaceAll('#', '');
    if (hexColor.length == 6) {
      hexColor = 'FF' + hexColor;
    }
    return int.parse(hexColor, radix: 16);
  }
}
