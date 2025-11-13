import 'dart:async';

// Deprecated packages removed: background_location, telephony, flutter_background_service
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:geolocator/geolocator.dart';
import 'package:wosafe/shake_detector.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibration/vibration.dart';
import 'package:workmanager/workmanager.dart';
import 'package:url_launcher/url_launcher.dart';

// Replaced legacy background service logic with lightweight initialization helper.
Future<void> initializeShakeSOS() async {
  WidgetsFlutterBinding.ensureInitialized();

  // BackgroundLocation.getLocationUpdates((location) {
  //   latt=location.latitude.toString();
  //   longg=location.longitude.toString();
  //   // _location.latitude = location.latitude.toString() as double;
  //   // _location.longitude = location.longitude.toString() as double;
  //   // prefs.setStringList("location",
  //   //     [location.latitude.toString(), location.longitude.toString()]);
  // });
  // _location.latitude=1.0 as double;

  LocationPermission perm = await Geolocator.checkPermission();
  if (perm == LocationPermission.denied ||
      perm == LocationPermission.deniedForever) {
    perm = await Geolocator.requestPermission();
  }
  Position userLocation = await Geolocator.getCurrentPosition(
    desiredAccuracy: LocationAccuracy.high,
  );

  print(userLocation);
  // Message for screen shake alert - not displayed but used for state tracking
  String screenShake = "Be strong, We are with you!";
  ShakeDetector.autoStart(
    shakeThresholdGravity: 7,
    onPhoneShake: () async {
      print("Test 1");
      final hasVibrator = await Vibration.hasVibrator() ?? false;
      if (hasVibrator) {
        print("Test 2");
        final customSupport =
            await Vibration.hasCustomVibrationsSupport() ?? false;
        if (customSupport) {
          print("Test 3");
          Vibration.vibrate(duration: 1000);
        } else {
          print("Test 4");
          Vibration.vibrate();
          await Future.delayed(Duration(milliseconds: 500));
          Vibration.vibrate();
        }
        print("Test 5");
      }
      print("Test 6");
      String link = '';
      print("Test 7");
      try {
        screenShake = "SOS alert Sent! Help is on the way.";
        double lat = userLocation.latitude;
        double long = userLocation.longitude;
        print("$lat ... $long");
        print("Test 9");
        link = "http://maps.google.com/?q=$lat,$long";
        SharedPreferences prefs = await SharedPreferences.getInstance();
        List<String> numbers = prefs.getStringList("numbers") ?? [];
        print(numbers);
        String error;
        try {
          if (numbers.isEmpty) {
            screenShake = "SOS alert Sent! Help is on the way.";
            print('No Contacts Found!');
            return;
          } else {
            // SharedPreferences.setMockInitialValues({});
            final message = Uri.encodeComponent(
              "Help Me! Track me here.\n$link",
            );
            for (final n in numbers) {
              final uri = Uri(
                scheme: 'sms',
                path: n,
                queryParameters: {'body': message},
              );
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri);
              }
            }
            prefs.setBool("alerted", true);
            screenShake = "SOS alert Sent! Help is on the way.";
          }
        } on PlatformException catch (e) {
          if (e.code == 'PERMISSION_DENIED') {
            error = 'Please grant permission';
            print('Error due to Denied: $error');
          }
          if (e.code == 'PERMISSION_DENIED_NEVER_ASK') {
            error = 'Permission denied- please enable it from app settings';
            print("Error due to not Asking: $error");
          }
        }
        print("Test 10");
        print(link);
      } catch (e) {
        print("Test 11");
        // screenShake = "SOS alert Sent! Help is on the way.";
        // double lat =1.0;
        // double long = 2.0;
        // print("$lat ... $long");
        // print("Test 9");
        // link = "http://maps.google.com/?q=$lat,$long";
        // SharedPreferences prefs = await SharedPreferences.getInstance();
        // List<String> numbers = prefs.getStringList("numbers") ?? [];
        // print(numbers);
        // String error;
        // try {
        //   if (numbers.isEmpty) {
        //     screenShake = "No contacts found, Please call 100 ASAP.";
        //     debugPrint(
        //       'No Contacts Found!',
        //     );
        //     return;
        //   } else {
        //     for (int i = 0; i < numbers.length; i++) {
        //       //Here I used telephony to send sms messages to the saved contacts.
        //       Telephony.backgroundInstance.sendSms(
        //           to: numbers[i], message: "Help Me! Track me here.\n$link");
        //     }
        //     prefs.setBool("alerted", true);
        //     screenShake = "SOS alert Sent! Help is on the way.";
        //   }
        // } on PlatformException catch (e) {
        //   if (e.code == 'PERMISSION_DENIED') {
        //     error = 'Please grant permission';
        //     print('Error due to Denied: $error');
        //   }
        //   if (e.code == 'PERMISSION_DENIED_NEVER_ASK') {
        //     error = 'Permission denied- please enable it from app settings';
        //     print("Error due to not Asking: $error");
        //   }
        // }
        print(e);
      }
    },
  );
  print("Test 12");
  // on initial call to onStart() this will call which brings the background
  // service to life
  // Could integrate local notifications here if desired
}

//GET HOME SAFE _ WORK MANAGER SET TO 15 minutes frequency

// This fumction is attached to get home safe functionality
// which will send the user location data to his/her selected
// contact after every 15 minutes.

// Its simply a workManager which is executing a given task perioadically
// afeter every 15 minutes

void callbackDispatcher() {
  print("hello");
  Workmanager().executeTask((task, inputData) async {
    final contact = inputData?['contact'];
    if (contact == null) return true;
    final prefs = await SharedPreferences.getInstance();
    print(contact);
    final location = prefs.getStringList("location") ?? ["0.0", "0.0"];
    String link = "http://maps.google.com/?q=${location[0]},${location[1]}";
    print(location);
    print(link);
    final body = Uri.encodeComponent("I am on my way! Track me here.\n$link");
    final uri = Uri(
      scheme: 'sms',
      path: contact,
      queryParameters: {'body': body},
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
    return true;
  });
}

// I hope this project have helped you
// And I am just happy that I have helped you in any way :)
// May your all wishes come true - Happy Fluttering <3
