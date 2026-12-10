import 'package:android_intent_plus/android_intent.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wosafe/Dashboard/Settings/About.dart';
import 'package:wosafe/Dashboard/Settings/ChangePin.dart';
import 'package:wosafe/theme.dart';

/// Shown as a tab in the bottom bar, so it has no back button.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool safeShake = true;
  int pin = -1111;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      safeShake = p.getBool("safeShake") ?? true;
      pin = p.getInt('pin') ?? -1111;
    });
  }

  Future<void> _open(Widget page) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    _load(); // PIN may have changed
  }

  void _share() => AndroidIntent(
    action: 'android.intent.action.SEND',
    type: 'text/plain',
    arguments: {
      'android.intent.extra.TEXT':
          'I use wosafe to stay safe - SOS alerts with live location, scream and shake detection.',
    },
  ).launchChooser('Share wosafe');

  @override
  Widget build(BuildContext context) {
    final hasPin = pin != -1111;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        Text("Settings", style: W.display(28)),
        const SizedBox(height: 20),
        _row(
          color: hasPin ? W.mint : W.butter,
          icon: "assets/pin.png",
          title: hasPin ? "Change SOS PIN" : "Create an SOS PIN",
          hint: hasPin
              ? "Needed to stop an SOS alert"
              : "Without a PIN, anyone holding your phone can stop an SOS",
          onTap: () => _open(ChangePinScreen(pin: pin)),
        ),
        _row(
          color: W.lavender,
          icon: "assets/shake.png",
          title: "Shake to send SOS",
          hint: "Shake your phone hard 3 times while wosafe is open",
          trailing: Switch(
            value: safeShake,
            onChanged: (v) {
              setState(() => safeShake = v);
              SharedPreferences.getInstance().then(
                (p) => p.setBool("safeShake", v),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        _row(
          color: Colors.white,
          icon: "assets/share.png",
          title: "Share wosafe",
          hint: "Send the app to a friend",
          onTap: _share,
        ),
        _row(
          color: Colors.white,
          icon: "assets/info.png",
          title: "About wosafe",
          hint: "Who made it and why",
          onTap: () => _open(AboutUs()),
        ),
      ],
    );
  }

  Widget _row({
    required Color color,
    required String icon,
    required String title,
    required String hint,
    VoidCallback? onTap,
    Widget? trailing,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Tile(
        color: color,
        onTap: onTap,
        padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
        child: Row(
          children: [
            IconBadge(icon, size: 44),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    hint,
                    style: const TextStyle(color: W.inkSoft, fontSize: 13.5),
                  ),
                ],
              ),
            ),
            trailing ??
                const Icon(Icons.chevron_right_rounded, color: W.inkSoft),
          ],
        ),
      ),
    );
  }
}
