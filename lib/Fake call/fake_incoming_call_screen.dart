import 'package:flutter/material.dart';
import 'package:flutter_ringtone_player/flutter_ringtone_player.dart';
import 'package:wosafe/theme.dart';

class FakeCallScreen extends StatefulWidget {
  static final String route = '/fakeCallScreen';

  final String callerName;

  const FakeCallScreen({super.key, this.callerName = 'Mom'});

  @override
  State<FakeCallScreen> createState() => _FakeCallScreenState();
}

class _FakeCallScreenState extends State<FakeCallScreen> {
  final FlutterRingtonePlayer _ringtonePlayer = FlutterRingtonePlayer();
  bool _answered = false;

  @override
  void initState() {
    super.initState();
    _ringtonePlayer.play(
      android: AndroidSounds.ringtone,
      ios: IosSounds.glass,
      // looping: true, // Android only - API >= 28
      // volume: 10.0, // Android only - API >= 28
    );
  }

  @override
  void dispose() {
    _ringtonePlayer.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: W.ink,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 80, 20, 48),
          child: Column(
            children: <Widget>[
              Text(
                _answered ? 'Connected' : 'Incoming call',
                style: const TextStyle(color: Colors.white70, fontSize: 16),
              ),
              const SizedBox(height: 12),
              Text(
                widget.callerName,
                textAlign: TextAlign.center,
                style: W.display(40, color: Colors.white),
              ),
              const SizedBox(height: 6),
              const Text(
                'Mobile',
                style: TextStyle(color: Colors.white54, fontSize: 15),
              ),
              const SizedBox(height: 48),
              const CircleAvatar(
                radius: 56,
                backgroundColor: Colors.white12,
                child: Icon(Icons.person, size: 64, color: Colors.white70),
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: <Widget>[
                  _callButton(
                    label: 'Decline',
                    icon: Icons.call_end_rounded,
                    color: const Color(0xFFE53935),
                    onTap: () {
                      _ringtonePlayer.stop();
                      Navigator.pop(context);
                    },
                  ),
                  if (!_answered)
                    _callButton(
                      label: 'Accept',
                      icon: Icons.phone,
                      color: const Color(0xFF34C759),
                      onTap: () {
                        _ringtonePlayer.stop();
                        setState(() => _answered = true);
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _callButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: color,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              width: 72,
              height: 72,
              child: Icon(icon, color: Colors.white, size: 32),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(label, style: const TextStyle(color: Colors.white70)),
      ],
    );
  }
}
