import 'dart:async';

import 'package:flutter/material.dart';
import 'package:wosafe/theme.dart';
import 'package:wosafe/sos.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wosafe/Dashboard/ContactScreens/phonebook_view.dart';

class SafeHome extends StatefulWidget {
  const SafeHome({Key? key}) : super(key: key);

  @override
  _SafeHomeState createState() => _SafeHomeState();
}

class _SafeHomeState extends State<SafeHome> {
  bool getHomeSafeActivated = false;
  List<String> numbers = [];
  // Static so the timer survives this widget being rebuilt (tab switches).
  // ponytail: in-app timer stops when the app is killed; needs a foreground
  // service for true background sharing.
  static Timer? timer;
  static String? sharingWith;

  checkGetHomeActivated() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    // A saved "on" without a live timer means the app was restarted.
    final running = (prefs.getBool("getHomeSafe") ?? false) && timer != null;
    prefs.setBool("getHomeSafe", running);
    if (mounted) setState(() => getHomeSafeActivated = running);
  }

  changeStateOfHomeSafe(value) async {
    toast(value ? "Location sent. Next update in 15 minutes" : "Stopped sharing your location");
    SharedPreferences prefs = await SharedPreferences.getInstance();

    prefs.setBool("getHomeSafe", value);
    if (mounted) setState(() => getHomeSafeActivated = value);
  }

  @override
  void initState() {
    super.initState();
    checkGetHomeActivated();
    // if(getHomeSafeActivated){
    //   print("&&&&&&&&&&&&&&&&&&&*****************");
    //   Timer.periodic(Duration(seconds: 10), (Timer t) => sendPeriodicMsg());
    // }
  }

  static void sendPeriodicMsg(String number) {
    sendSosSms("I am on my way, track me here", only: [number]);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
      child: Tile(
        color: W.sky,
        onTap: () => showModelSafeHome(getHomeSafeActivated),
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            const IconBadge("assets/route.jpg", size: 46),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Get home safe",
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                  const Text(
                    "Shares your location every 15 minutes",
                    style: TextStyle(color: W.inkSoft, fontSize: 13.5),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: getHomeSafeActivated ? W.skyDeep : Colors.white.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                getHomeSafeActivated ? "On" : "Off",
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5,
                  color: getHomeSafeActivated ? Colors.white : W.inkSoft,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _start(String entry) {
    final number = numbersFrom([entry]).firstOrNull;
    if (number == null) {
      toast("That contact has no phone number", bad: true);
      return;
    }
    sharingWith = entry.split("***").first;
    timer?.cancel();
    sendPeriodicMsg(number);
    timer = Timer.periodic(
      const Duration(minutes: 15),
      (_) => sendPeriodicMsg(number),
    );
    changeStateOfHomeSafe(true);
  }

  void _stop() {
    timer?.cancel();
    timer = null;
    sharingWith = null;
    changeStateOfHomeSafe(false);
  }

  Future<void> showModelSafeHome(bool _) async {
    final contacts = await getSOSNumbers();
    if (!mounted) return;
    String? picked;
    showSheet(
      context,
      title: "Get home safe",
      hint:
          "Sends your location to one person now, then every 15 minutes while wosafe is open.",
      builder: (c, set) {
        if (getHomeSafeActivated) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Tile(
                color: W.mint,
                child: Row(
                  children: [
                    InitialAvatar(sharingWith ?? "?"),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        "Sharing with ${sharingWith ?? "your contact"}",
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: W.coral),
                onPressed: () {
                  _stop();
                  Navigator.pop(c);
                },
                child: const Text("Stop sharing"),
              ),
            ],
          );
        }
        if (contacts.isEmpty) {
          return Tile(
            color: W.butter,
            onTap: () {
              Navigator.pop(c);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PhoneBook()),
              );
            },
            child: const Row(
              children: [
                Expanded(
                  child: Text(
                    "Add at least one SOS contact first",
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                Icon(Icons.chevron_right_rounded),
              ],
            ),
          );
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "Who should get your location?",
              style: TextStyle(fontWeight: FontWeight.w700, color: W.inkSoft),
            ),
            const SizedBox(height: 10),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final e in contacts)
                    ContactRow(
                      e,
                      selected: picked == e,
                      onTap: () => set(() => picked = e),
                      trailing: Icon(
                        picked == e
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_off_rounded,
                        color: picked == e ? W.lavenderDeep : W.inkSoft,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: picked == null
                  ? null
                  : () {
                      _start(picked!);
                      Navigator.pop(c);
                    },
              child: const Text("Start sharing"),
            ),
          ],
        );
      },
    );
  }

  Future<List<String>> getSOSNumbers() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    numbers = prefs.getStringList("numbers") ?? [];

    return numbers;
  }
}
