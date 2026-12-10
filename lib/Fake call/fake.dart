import 'package:flutter/material.dart';
import 'package:wosafe/Fake%20call/fake_incoming_call_screen.dart';
import 'package:wosafe/theme.dart';

class Fake extends StatefulWidget {
  const Fake({super.key});

  @override
  State<Fake> createState() => _FakeState();
}

class _FakeState extends State<Fake> {
  final TextEditingController _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _incomingCall() {
    if (!mounted) return;
    final name = _name.text.trim();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            FakeCallScreen(callerName: name.isEmpty ? 'Mom' : name),
        fullscreenDialog: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          children: <Widget>[
            Text('Fake call', style: W.display(28)),
            const SizedBox(height: 6),
            const Text(
              'Your phone rings with a pretend call, so you have a reason to step away.',
              style: TextStyle(color: W.inkSoft, fontSize: 15),
            ),
            const SizedBox(height: 24),
            Tile(
              color: W.lavender,
              child: Row(
                children: [
                  const IconBadge('assets/call.png'),
                  const SizedBox(width: 14),
                  Expanded(
                    child: TextField(
                      controller: _name,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Who is calling?',
                        hintText: 'Mom',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _incomingCall,
              child: const Text('Call me now'),
            ),
            const SizedBox(height: 12),
            FilledButton.tonal(
              style: FilledButton.styleFrom(
                backgroundColor: W.blush,
                foregroundColor: W.coral,
              ),
              onPressed: () =>
                  Future.delayed(const Duration(seconds: 5), _incomingCall),
              child: const Text('Call me in 5 seconds'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () {
                // End all calls - navigate back to dismiss any open dialogs/screens
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              child: const Text('Back to home'),
            ),
            const SizedBox(height: 16),
            Image.asset(
              "assets/bk_women.png",
              height: MediaQuery.of(context).size.height / 5,
            ),
          ],
        ),
      ),
    );
  }
}
