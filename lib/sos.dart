import 'package:another_telephony/telephony.dart';
import 'package:flutter/material.dart';
import 'package:wosafe/theme.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Saved contacts are stored as "name***number"; returns the non-empty numbers.
Future<List<String>> savedNumbers() async {
  final prefs = await SharedPreferences.getInstance();
  return numbersFrom(prefs.getStringList("numbers") ?? []);
}

List<String> numbersFrom(List<String> entries) => entries
    .map((e) => e.split("***").last.trim())
    .where((n) => n.isNotEmpty)
    .toList();

/// Google Maps link to the current position. Falls back to the last known
/// position, so an SOS still goes out when GPS is off or slow.
Future<String> locationLink() async {
  Position? p;
  try {
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    p = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
      timeLimit: const Duration(seconds: 10),
    );
  } catch (_) {
    try {
      p = await Geolocator.getLastKnownPosition();
    } catch (_) {}
  }
  return p == null
      ? "(location unavailable)"
      : "https://maps.google.com/?q=${p.latitude},${p.longitude}";
}

/// Texts [message] + location to [only], or to every saved contact.
Future<void> sendSosSms(String message, {List<String>? only}) async {
  final numbers = only ?? await savedNumbers();
  if (numbers.isEmpty) {
    toast('No SOS contacts yet. Add one in Contacts.', bad: true);
    return;
  }
  if (!await Permission.sms.request().isGranted) {
    toast('Allow SMS in App info > Permissions so SOS can send texts.', bad: true);
    return;
  }
  final text = "$message\n${await locationLink()}";
  var sent = 0;
  for (final n in numbers) {
    try {
      await Telephony.instance.sendSms(to: n, message: text, isMultipart: true);
      sent++;
    } catch (e) {
      debugPrint('SMS to $n failed: $e');
    }
  }
  final ok = sent == numbers.length;
  toast(
    ok
        ? 'Alert sent to $sent contact(s)'
        : 'Sent $sent of ${numbers.length}. Check signal or SMS balance.',
    good: ok,
    bad: !ok,
  );
}

/// Cleans a phonebook number for SMS. Indian numbers become +91XXXXXXXXXX;
/// anything already in `+<country>` form or unrecognised is kept as typed.
String normalizePhone(String raw) {
  final n = raw.replaceAll(RegExp(r'[^+\d]'), '');
  if (n.startsWith('+')) return n;
  if (n.length == 10) return '+91$n';
  if (n.length == 11 && n.startsWith('0')) return '+91${n.substring(1)}';
  if (n.length == 12 && n.startsWith('91')) return '+$n';
  return n;
}
