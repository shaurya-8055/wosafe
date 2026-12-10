import 'dart:async';

import 'package:flutter/material.dart';
import 'package:vibration/vibration.dart';
import 'package:wosafe/theme.dart';

bool _open = false;

/// Full-screen 10 s countdown before an automatic SOS (scream, shake), so a
/// false alarm costs a tap instead of a text to everyone.
/// Resolves true to send (time ran out or "Send now"), false if cancelled.
/// A second trigger while one countdown is showing is ignored (returns false).
Future<bool> sosCountdown(BuildContext context, String reason) async {
  if (_open) return false;
  _open = true;
  try {
    final send = await Navigator.of(context, rootNavigator: true).push<bool>(
      PageRouteBuilder(
        opaque: true,
        fullscreenDialog: true,
        pageBuilder: (_, __, ___) => _Countdown(reason),
        transitionsBuilder: (_, a, __, child) =>
            FadeTransition(opacity: a, child: child),
      ),
    );
    return send ?? false;
  } finally {
    _open = false;
  }
}

class _Countdown extends StatefulWidget {
  final String reason;
  const _Countdown(this.reason);

  @override
  State<_Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<_Countdown> {
  static const seconds = 10;
  int left = seconds;
  late final Timer _t;

  @override
  void initState() {
    super.initState();
    Vibration.vibrate(duration: 400).ignore();
    _t = Timer.periodic(const Duration(seconds: 1), (_) {
      if (left <= 1) return _close(true);
      setState(() => left--);
      Vibration.vibrate(duration: 150).ignore();
    });
  }

  void _close(bool send) {
    _t.cancel();
    if (mounted) Navigator.pop(context, send);
  }

  @override
  void dispose() {
    _t.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // back gesture must not silently cancel or send
      child: Scaffold(
        backgroundColor: W.coral,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.reason,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Sending SOS to your contacts in",
                  style: W.display(26, color: Colors.white),
                ),
                Expanded(
                  child: Center(
                    child: Semantics(
                      liveRegion: true,
                      label: "$left seconds",
                      child: Text(
                        "$left",
                        style: W.display(140, color: Colors.white),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 64,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: W.ink,
                      textStyle: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onPressed: () => _close(false),
                    child: const Text("Cancel, I'm safe"),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 54,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white, width: 2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onPressed: () => _close(true),
                    child: const Text("Send now"),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
