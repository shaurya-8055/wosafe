// import 'package:camera_platform_interface/src/types/camera_description.dart';
import 'package:flutter/material.dart';
import 'package:flutter_phone_direct_caller/flutter_phone_direct_caller.dart';
import 'package:flutter/services.dart';
// import 'package:alan_voice/alan_voice.dart';
import 'package:permission_handler/permission_handler.dart' as appPermissions;
// PinPut deprecated path; use pinput modern widget
import 'package:wosafe/shake_detector.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wosafe/sos.dart';
import 'package:wosafe/sos_countdown.dart';
import 'package:wosafe/theme.dart';
import 'package:wosafe/Dashboard/Home.dart';
import 'package:wosafe/blog/blog_screen.dart';
import 'package:wosafe/Dashboard/Settings/SettingsScreen.dart';
import 'package:wosafe/Dashboard/ContactScreens/MyContacts.dart';

class Dashboard extends StatefulWidget {
  final int pageIndex;
  const Dashboard({Key? key, this.pageIndex = 0}) : super(key: key);

  @override
  _DashboardState createState() => _DashboardState(currentPage: pageIndex);
}

class _DashboardState extends State<Dashboard>
    with SingleTickerProviderStateMixin {
  _DashboardState({this.currentPage = 0});

  // (icon, label, screen). SOS sits between index 1 and 2.
  final _tabs = <(IconData, String, Widget)>[
    (Icons.home_rounded, "Home", const Home()),
    (Icons.auto_stories_rounded, "Articles", const BlogScreen()),
    (Icons.people_alt_rounded, "Contacts", const MyContactsScreen()),
    (Icons.tune_rounded, "Settings", const SettingsScreen()),
  ];
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );
  bool alerted = false;
  int currentPage = 0;
  late SharedPreferences prefs;
  late ShakeDetector _shake;
  final TextEditingController _pinPutController = TextEditingController();
  final FocusNode _pinPutFocusNode = FocusNode();
  bool pinChanged = false;

  @override
  void initState() {
    super.initState();
    _shake = ShakeDetector.autoStart(
      // ponytail: fixed threshold (3 shakes over 3g within 3s); raise it if
      // walking/running ever triggers false SOS on real devices.
      shakeThresholdGravity: 3.0,
      onPhoneShake: () async {
        final prefs = await SharedPreferences.getInstance();
        if (!(prefs.getBool("safeShake") ?? true) || alerted || !mounted) {
          return;
        }
        if (await sosCountdown(context, "Shake detected")) sendAlertSMS(true);
      },
    );
    // getBattery();
    checkAlertSharedPreferences();
    checkPermission();
  }

  // getBattery() async{
  //   print(await _battery.batteryLevel);
  // }

  checkAlertSharedPreferences() async {
    prefs = await SharedPreferences.getInstance();
    if (mounted)
      setState(() {
        alerted = prefs.getBool("alerted") ?? false;
      });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(14, 0, 14, 10),
        child: SizedBox(
          height: 100,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              Container(
                height: 70,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: W.ink,
                  borderRadius: BorderRadius.circular(35),
                  boxShadow: [
                    BoxShadow(
                      color: W.ink.withValues(alpha: 0.25),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    _tab(0),
                    _tab(1),
                    const SizedBox(width: 92),
                    _tab(2),
                    _tab(3),
                  ],
                ),
              ),
              Positioned(top: 0, child: _sosButton()),
            ],
          ),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: currentPage,
          children: [for (final t in _tabs) t.$3],
        ),
      ),
    );
  }

  Widget _tab(int index) {
    final (icon, label, _) = _tabs[index];
    final active = currentPage == index;
    final fg = active ? W.ink : Colors.white.withValues(alpha: 0.65);
    return Expanded(
      child: Semantics(
        selected: active,
        button: true,
        label: label,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => currentPage = index),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                width: 52,
                height: 30,
                decoration: BoxDecoration(
                  color: active ? W.blush : Colors.transparent,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(icon, size: 21, color: fg),
              ),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  color: active ? Colors.white : fg,
                  fontSize: 11.5,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _onSos() async {
    if (!alerted) return sendAlertSMS(true);
    final pin = prefs.getInt('pin') ?? -1111;
    pin == -1111 ? sendAlertSMS(false) : showPinModelBottomSheet(pin);
  }

  Widget _sosButton() {
    final still = MediaQuery.of(context).disableAnimations || alerted;
    if (still) {
      _breath.stop();
    } else if (!_breath.isAnimating) {
      _breath.repeat();
    }
    final core = alerted ? W.ink : W.coral;
    return Semantics(
      button: true,
      label: alerted ? "Stop SOS alert" : "Send SOS alert",
      child: GestureDetector(
        onTap: _onSos,
        child: SizedBox(
          width: 92,
          height: 92,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Breathing ring: the one ambient animation, it points at SOS.
              AnimatedBuilder(
                animation: _breath,
                builder: (_, __) {
                  final t = still ? 0.0 : _breath.value;
                  return Container(
                    width: 76 + 16 * t,
                    height: 76 + 16 * t,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: W.coral.withValues(alpha: 0.35 * (1 - t)),
                    ),
                  );
                },
              ),
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: core,
                  border: Border.all(color: W.canvas, width: 5),
                ),
                alignment: Alignment.center,
                child: Text(
                  alerted ? "Stop" : "SOS",
                  style: W.display(alerted ? 17 : 21, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  checkPermission() async {
    // One batched request; asking from several places at once makes
    // permission_handler throw "a request is already running".
    await [
      appPermissions.Permission.location,
      appPermissions.Permission.contacts,
      appPermissions.Permission.phone,
      appPermissions.Permission.sms,
      appPermissions.Permission.microphone,
    ].request();
  }

  @override
  void dispose() {
    _breath.dispose();
    _shake.stopListening();
    super.dispose();
  }

  sendAlertSMS(bool isAlert) async {
    final prefs = await SharedPreferences.getInstance();
    if ((await savedNumbers()).isEmpty) {
      if (mounted) showLocAlert(context);
      return;
    }
    prefs.setBool("alerted", isAlert);
    if (mounted) setState(() => alerted = isAlert);
    if (!isAlert) {
      toast("Telling your contacts this was a false alarm");
    }
    await sendSosSms(isAlert ? "Help Me! SOS" : "I am safe now, track me here");
  }

  void showPinModelBottomSheet(int userPin) {
    _pinPutController.clear();
    showSheet(
      context,
      title: "Stop the SOS alert",
      hint: "Enter your 4-digit PIN. Your contacts will get a message that you're safe.",
      builder: (c, set) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(c).viewInsets.bottom + 8),
        child: Center(
          child: PinBoxes(
            controller: _pinPutController,
            focusNode: _pinPutFocusNode,
            autofocus: true,
            onCompleted: (pin) {
              if (int.tryParse(pin) == userPin) {
                Navigator.pop(c);
                toast("Glad you're safe. Telling your contacts now", good: true);
                sendAlertSMS(false);
              } else {
                _pinPutController.clear();
                toast("Wrong PIN. Try again", bad: true);
              }
            },
          ),
        ),
      ),
    );
  }

  void showLocAlert(BuildContext context) {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text("No SOS contacts yet"),
        content: const Text(
          "SOS texts the people you add in Contacts. Add someone you trust, or call 112 now if you need help.",
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(c);
              FlutterPhoneDirectCaller.callNumber("112");
            },
            style: TextButton.styleFrom(foregroundColor: W.coral),
            child: const Text("Call 112"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(c);
              setState(() => currentPage = 2);
            },
            child: const Text("Add contacts"),
          ),
        ],
      ),
    );
  }
}
