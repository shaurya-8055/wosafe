import 'dart:async';

// import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:wosafe/Dashboard/Dashboard.dart';
import 'package:location/location.dart' as location_pkg;
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wosafe/Onboarding/onboarding_screen.dart';
import 'package:wosafe/background_services.dart';
import 'package:workmanager/workmanager.dart';

// List<CameraDescription> cameras;
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Background service removed for stability; using Workmanager only
  Workmanager().initialize(callbackDispatcher, isInDebugMode: true);

  // Set orientation preferences
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]).then((_) {
    runApp(MyApp());
  });
}

// Request location permissions after app starts
Future<void> requestLocationPermissions() async {
  try {
    final location_pkg.Location location = location_pkg.Location();
    bool serviceEnabled = await location.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await location.requestService();
    }

    if (serviceEnabled) {
      location_pkg.PermissionStatus permissionGranted = await location
          .hasPermission();
      if (permissionGranted == location_pkg.PermissionStatus.denied) {
        await location.requestPermission();
      }
    }
  } catch (e) {
    print('Location permission error: $e');
  }
}

// Request all app permissions
Future<void> requestAllPermissions() async {
  // Request location first
  await requestLocationPermissions();

  // Request other critical permissions
  try {
    Map<Permission, PermissionStatus> statuses = await [
      Permission.contacts,
      Permission.phone,
      Permission.sms,
      Permission.camera,
      Permission.microphone,
      Permission.storage,
      Permission.notification,
    ].request();

    // Log permission results
    statuses.forEach((permission, status) {
      print('$permission: $status');
    });
  } catch (e) {
    print('Permission request error: $e');
  }
}

class MyApp extends StatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    // Request all permissions after UI is initialized
    Future.delayed(Duration(milliseconds: 1000), () {
      requestAllPermissions();
    });
  }

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'WoSafe',
      theme: ThemeData(
        fontFamily: GoogleFonts.poppins().fontFamily,
        primarySwatch: Colors.blue,
      ),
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
