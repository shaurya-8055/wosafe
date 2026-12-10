import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:wosafe/HiddenCamera/detection.dart';
import 'package:wosafe/theme.dart';

// ---------- Pure logic (unit-tested in test/spy_check_test.dart) ----------

/// Very bright, small points in a luminance (Y) plane, as normalised (u, v)
/// image coordinates. With exposure turned down, a lens reflecting the torch
/// or a glowing IR LED is one of the few things that still saturates.
/// ponytail: plain threshold + spacing, no blob shape analysis; swap for a
/// trained model (like SweepLED) if false marks on lamps become a problem.
List<Offset> brightSpots(
  Uint8List y,
  int width,
  int height,
  int rowStride, {
  int threshold = 245,
  int step = 6,
  int max = 6,
}) {
  final hits = <(int, int, int)>[];
  for (var r = 0; r < height; r += step) {
    for (var c = 0; c < width; c += step) {
      final v = y[r * rowStride + c];
      if (v >= threshold) hits.add((v, c, r));
    }
  }
  hits.sort((a, b) => b.$1.compareTo(a.$1));
  final minGap = width ~/ 12;
  final picked = <(int, int)>[];
  for (final (_, c, r) in hits) {
    if (picked.length >= max) break;
    if (picked.every((p) => (p.$1 - c).abs() > minGap || (p.$2 - r).abs() > minGap)) {
      picked.add((c, r));
    }
  }
  return [for (final (c, r) in picked) Offset(c / width, r / height)];
}

/// Maps a normalised sensor point onto the upright preview.
Offset toScreen(Offset p, int sensorOrientation, {required bool mirror}) {
  final (u, v) = (p.dx, p.dy);
  final o = switch (sensorOrientation) {
    90 => Offset(1 - v, u),
    180 => Offset(1 - u, 1 - v),
    270 => Offset(v, 1 - u),
    _ => Offset(u, v),
  };
  return mirror ? Offset(1 - o.dx, o.dy) : o;
}

/// All other host addresses in this phone's /24 Wi-Fi subnet.
List<String> subnetHosts(String ip) {
  final parts = ip.split('.');
  final base = parts.take(3).join('.');
  return [
    for (var i = 1; i < 255; i++)
      if ('$i' != parts.last) '$base.$i',
  ];
}

// ---------- Screen ----------

enum _Answer { clear, flagged }

class SpyCheckScreen extends StatefulWidget {
  const SpyCheckScreen({super.key});

  @override
  State<SpyCheckScreen> createState() => _SpyCheckScreenState();
}

class _SpyCheckScreenState extends State<SpyCheckScreen> {
  int step = 0;
  final answers = <int, _Answer>{};
  List<String> wifiFindings = [];

  static const _titles = [
    "Lens glint sweep",
    "Infrared scan",
    "Wi-Fi scan",
    "Check hiding spots",
  ];

  void _answer(_Answer a) => setState(() {
    answers[step] = a;
    step++;
  });

  @override
  Widget build(BuildContext context) {
    final done = step >= _titles.length;
    return Scaffold(
      appBar: AppBar(
        title: Text(done ? "Your result" : _titles[step]),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(14),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
            child: Row(
              children: [
                for (var i = 0; i < _titles.length; i++)
                  Expanded(
                    child: Container(
                      height: 4,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        color: i < step
                            ? (answers[i] == _Answer.flagged ? W.coral : W.mintDeep)
                            : i == step
                            ? W.lavenderDeep
                            : W.line,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: switch (step) {
          0 => _CameraStep(
            key: const ValueKey("glint"),
            front: false,
            torch: true,
            how:
                "Turn the room lights off. Point the back camera around the room slowly, about 1 metre away. A hidden lens shows up as a small, sharp bright dot. Pink rings mark the brightest spots.",
            onAnswer: _answer,
          ),
          1 => _CameraStep(
            key: const ValueKey("ir"),
            front: true,
            torch: false,
            how:
                "Keep the lights off. Night-vision cameras have infrared lights you can't see, but the front camera often can. Look for small purple or white glowing dots.",
            onAnswer: _answer,
          ),
          2 => _WifiStep(
            onDone: (found) {
              wifiFindings = found;
              _answer(found.isEmpty ? _Answer.clear : _Answer.flagged);
            },
          ),
          3 => _SpotsStep(onAnswer: _answer),
          _ => _result(),
        },
      ),
    );
  }

  Widget _result() {
    final flagged = answers.values.contains(_Answer.flagged);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Tile(
          color: flagged ? W.blush : W.mint,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                flagged ? Icons.warning_amber_rounded : Icons.check_circle_rounded,
                color: flagged ? W.coral : W.mintDeep,
                size: 36,
              ),
              const SizedBox(height: 10),
              Text(
                flagged ? "Something needs a closer look" : "No signs of a camera found",
                style: W.display(22),
              ),
              const SizedBox(height: 6),
              Text(
                flagged
                    ? "One or more checks found something. It may be harmless, like a router or a shiny screw, but don't ignore it."
                    : "These checks find most hidden cameras, but no phone can prove a room is completely clean. Trust your instincts.",
                style: const TextStyle(color: W.inkSoft, height: 1.45),
              ),
            ],
          ),
        ),
        if (wifiFindings.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            "Devices streaming video on this Wi-Fi: ${wifiFindings.join(", ")}",
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
        if (flagged) ...[
          const SizedBox(height: 20),
          Text("What to do", style: W.display(19)),
          const SizedBox(height: 8),
          for (final t in const [
            "Don't touch or move the device. Take a photo of it.",
            "Leave the room if you feel unsafe.",
            "Tell the hotel or property owner, and ask for another room.",
            "Report it to the police: call 112, or 1930 if images may be online.",
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 7, right: 10),
                    child: CircleAvatar(radius: 3, backgroundColor: W.coral),
                  ),
                  Expanded(child: Text(t, style: const TextStyle(height: 1.4))),
                ],
              ),
            ),
        ],
        const SizedBox(height: 20),
        FilledButton(
          onPressed: () => setState(() {
            step = 0;
            answers.clear();
            wifiFindings = [];
          }),
          child: const Text("Check again"),
        ),
      ],
    );
  }
}

class _AnswerButtons extends StatelessWidget {
  final ValueChanged<_Answer> onAnswer;
  const _AnswerButtons(this.onAnswer);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: Row(
        children: [
          Expanded(
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: W.blush,
                foregroundColor: W.coral,
              ),
              onPressed: () => onAnswer(_Answer.flagged),
              child: const Text("I saw something"),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FilledButton(
              onPressed: () => onAnswer(_Answer.clear),
              child: const Text("Nothing, next"),
            ),
          ),
        ],
      ),
    );
  }
}

class _CameraStep extends StatefulWidget {
  final bool front;
  final bool torch;
  final String how;
  final ValueChanged<_Answer> onAnswer;
  const _CameraStep({
    super.key,
    required this.front,
    required this.torch,
    required this.how,
    required this.onAnswer,
  });

  @override
  State<_CameraStep> createState() => _CameraStepState();
}

class _CameraStepState extends State<_CameraStep> {
  CameraController? cam;
  String? error;
  List<Offset> spots = [];
  DateTime _last = DateTime(0);
  late bool front = widget.front;

  @override
  void initState() {
    super.initState();
    _open();
  }

  Future<void> _open() async {
    await cam?.dispose();
    cam = null;
    if (!await Permission.camera.request().isGranted) {
      setState(() => error = "Allow the camera so wosafe can scan the room.");
      return;
    }
    try {
      final all = await availableCameras();
      final want = front ? CameraLensDirection.front : CameraLensDirection.back;
      final desc = all.firstWhere(
        (c) => c.lensDirection == want,
        orElse: () => all.first,
      );
      final c = CameraController(
        desc,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );
      await c.initialize();
      // Dark picture: only glints and IR lights stay bright.
      await c.setExposureOffset(await c.getMinExposureOffset());
      if (widget.torch && !front) await c.setFlashMode(FlashMode.torch);
      await c.startImageStream(_onFrame);
      if (!mounted) {
        await c.dispose();
        return;
      }
      setState(() {
        cam = c;
        error = null;
      });
    } catch (e) {
      if (mounted) setState(() => error = "Couldn't open the camera ($e).");
    }
  }

  void _onFrame(CameraImage img) {
    final now = DateTime.now();
    if (now.difference(_last).inMilliseconds < 250) return;
    _last = now;
    final p = img.planes.first;
    final found = brightSpots(p.bytes, img.width, img.height, p.bytesPerRow);
    final c = cam;
    if (!mounted || c == null) return;
    setState(() {
      spots = [
        for (final s in found)
          toScreen(
            s,
            c.description.sensorOrientation,
            mirror: c.description.lensDirection == CameraLensDirection.front,
          ),
      ];
    });
  }

  @override
  void dispose() {
    cam?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = cam;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
          child: Text(widget.how, style: const TextStyle(color: W.inkSoft, height: 1.45)),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Container(
                color: W.ink,
                alignment: Alignment.center,
                child: error != null
                    ? Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          error!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white),
                        ),
                      )
                    : c == null
                    ? const CircularProgressIndicator(color: Colors.white)
                    : AspectRatio(
                        aspectRatio: 1 / c.value.aspectRatio,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            CameraPreview(c),
                            LayoutBuilder(
                              builder: (_, box) => Stack(
                                children: [
                                  for (final s in spots)
                                    Positioned(
                                      left: s.dx * box.maxWidth - 18,
                                      top: s.dy * box.maxHeight - 18,
                                      child: Container(
                                        width: 36,
                                        height: 36,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(color: W.blush, width: 3),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
          ),
        ),
        if (!widget.torch)
          TextButton.icon(
            onPressed: () {
              setState(() => front = !front);
              _open();
            },
            icon: const Icon(Icons.cameraswitch_rounded),
            label: Text(front ? "Try the back camera" : "Use the front camera"),
          ),
        _AnswerButtons(widget.onAnswer),
      ],
    );
  }
}

class _WifiStep extends StatefulWidget {
  final ValueChanged<List<String>> onDone;
  const _WifiStep({required this.onDone});

  @override
  State<_WifiStep> createState() => _WifiStepState();
}

class _WifiStepState extends State<_WifiStep> {
  String status = "Looking for this phone's Wi-Fi…";
  double progress = 0;
  List<String>? found;
  bool noWifi = false;

  @override
  void initState() {
    super.initState();
    _scan();
  }

  Future<void> _scan() async {
    final ifaces = await NetworkInterface.list(type: InternetAddressType.IPv4);
    final wifi = ifaces.where((i) => i.name.startsWith('wlan')).expand((i) => i.addresses);
    if (wifi.isEmpty) {
      setState(() {
        noWifi = true;
        status = "You're not on Wi-Fi. Join the room's Wi-Fi, then scan again.";
      });
      return;
    }
    final hosts = subnetHosts(wifi.first.address);
    final hits = <String>[];
    var checked = 0;
    // 32 at a time keeps it under ~10 s on a typical /24.
    for (var i = 0; i < hosts.length; i += 32) {
      if (!mounted) return;
      await Future.wait([
        for (final h in hosts.skip(i).take(32)) _rtsp(h).then((ok) => ok ? hits.add(h) : null),
      ]);
      checked += 32;
      setState(() {
        progress = (checked / hosts.length).clamp(0, 1);
        status = "Checked ${checked.clamp(0, hosts.length)} of ${hosts.length} addresses";
      });
    }
    setState(() => found = hits);
  }

  /// RTSP (554/8554) is how IP cameras stream video.
  Future<bool> _rtsp(String host) async {
    for (final port in const [554, 8554]) {
      try {
        final s = await Socket.connect(host, port, timeout: const Duration(milliseconds: 400));
        s.destroy();
        return true;
      } catch (_) {}
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final f = found;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            children: [
              const Text(
                "Many hidden cameras stream video over Wi-Fi. This checks every device on the Wi-Fi you're connected to. It can't see cameras on a different network or ones that only record to a memory card.",
                style: TextStyle(color: W.inkSoft, height: 1.45),
              ),
              const SizedBox(height: 20),
              if (f == null)
                Tile(
                  color: W.sky,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(status, style: const TextStyle(fontWeight: FontWeight.w600)),
                      if (!noWifi) ...[
                        const SizedBox(height: 12),
                        LinearProgressIndicator(
                          value: progress,
                          color: W.skyDeep,
                          backgroundColor: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ],
                    ],
                  ),
                )
              else
                Tile(
                  color: f.isEmpty ? W.mint : W.blush,
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    f.isEmpty
                        ? "No video-streaming devices found on this Wi-Fi."
                        : "Found ${f.length} device(s) streaming video: ${f.join(", ")}. It could be a camera, or a TV box or video recorder. Look around for it.",
                    style: const TextStyle(fontWeight: FontWeight.w600, height: 1.4),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: FilledButton(
            onPressed: noWifi
                ? () => widget.onDone(const [])
                : f == null
                ? null
                : () => widget.onDone(f),
            child: Text(noWifi ? "Skip this step" : "Next"),
          ),
        ),
      ],
    );
  }
}

class _SpotsStep extends StatefulWidget {
  final ValueChanged<_Answer> onAnswer;
  const _SpotsStep({required this.onAnswer});

  @override
  State<_SpotsStep> createState() => _SpotsStepState();
}

class _SpotsStepState extends State<_SpotsStep> {
  static const spots = [
    "Smoke alarm and AC vents",
    "Clocks and photo frames",
    "Phone chargers and USB plugs",
    "TV, set-top box and speakers",
    "Mirrors (touch a fingertip to it: no gap may mean two-way glass)",
    "Lamps, plants and shelves facing the bed or shower",
  ];
  final checked = <int>{};

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            children: [
              const Text(
                "Look closely at the places cameras are usually hidden. Tick each one as you check it.",
                style: TextStyle(color: W.inkSoft, height: 1.45),
              ),
              const SizedBox(height: 16),
              for (var i = 0; i < spots.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Tile(
                    color: checked.contains(i) ? W.mint : Colors.white,
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                    onTap: () => setState(
                      () => checked.contains(i) ? checked.remove(i) : checked.add(i),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          checked.contains(i)
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          color: checked.contains(i) ? W.mintDeep : W.inkSoft,
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Text(spots[i], style: const TextStyle(fontWeight: FontWeight.w600))),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              Tile(
                color: W.lavender,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LiveFeed()),
                ),
                child: const Row(
                  children: [
                    Expanded(
                      child: Text(
                        "Extra: magnetic reading near a suspicious object",
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded),
                  ],
                ),
              ),
            ],
          ),
        ),
        _AnswerButtons(widget.onAnswer),
      ],
    );
  }
}
