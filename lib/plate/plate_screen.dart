import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:wosafe/plate/plate.dart';
import 'package:wosafe/sos.dart';
import 'package:wosafe/theme.dart';

/// Read a cab's number plate on the phone (no internet) and text it, with
/// your location, to your SOS contacts before you get in.
class PlateScreen extends StatefulWidget {
  const PlateScreen({super.key});

  @override
  State<PlateScreen> createState() => _PlateScreenState();
}

class _PlateScreenState extends State<PlateScreen> {
  final _ocr = TextRecognizer(script: TextRecognitionScript.latin);
  final _plate = TextEditingController();
  final _note = TextEditingController();
  CameraController? cam;
  String? error;
  bool reading = false, sending = false;

  @override
  void initState() {
    super.initState();
    _open();
  }

  Future<void> _open() async {
    if (!await Permission.camera.request().isGranted) {
      if (mounted) {
        setState(() => error =
            "Allow the camera to read the plate. You can still type it below.");
      }
      return;
    }
    try {
      final all = await availableCameras();
      final c = CameraController(
        all.firstWhere(
          (c) => c.lensDirection == CameraLensDirection.back,
          orElse: () => all.first,
        ),
        ResolutionPreset.high,
        enableAudio: false,
      );
      await c.initialize();
      // Flash glares off reflective plates.
      await c.setFlashMode(FlashMode.off);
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

  Future<void> _read() async {
    final c = cam;
    if (c == null || reading) return;
    setState(() => reading = true);
    try {
      final shot = await c.takePicture();
      final text = await _ocr.processImage(InputImage.fromFilePath(shot.path));
      final plate = findPlate(text.text);
      if (!mounted) return;
      if (plate == null) {
        toast("Couldn't read a plate. Move closer, or type it below.", bad: true);
      } else {
        _plate.text = plate;
        toast("Check the number is right before sending.", good: true);
      }
    } catch (e) {
      toast("Couldn't read the plate. Type it below.", bad: true);
    } finally {
      if (mounted) setState(() => reading = false);
    }
  }

  Future<void> _send() async {
    setState(() => sending = true);
    final note = _note.text.trim();
    await sendSosSms(
      "Heads-up: I'm getting into vehicle ${_plate.text.trim().toUpperCase()}"
      "${note.isEmpty ? "" : " ($note)"}. My location:",
    );
    if (mounted) setState(() => sending = false);
  }

  @override
  void dispose() {
    cam?.dispose();
    _ocr.close();
    _plate.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = cam;
    final ok = looksLikePlate(_plate.text);
    return Scaffold(
      appBar: AppBar(title: const Text("Cab number plate")),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          children: [
            const Text(
              "Before you get in, point the camera at the cab's number plate and tap Read plate. Your contacts get the number and where you are.",
              style: TextStyle(color: W.inkSoft, height: 1.45),
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Container(
                height: 280,
                color: W.ink,
                alignment: Alignment.center,
                child: error != null
                    ? Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              error!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white, height: 1.4),
                            ),
                            TextButton(
                              onPressed: openAppSettings,
                              style: TextButton.styleFrom(foregroundColor: W.lavender),
                              child: const Text("Open settings"),
                            ),
                          ],
                        ),
                      )
                    : c == null
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Stack(
                        fit: StackFit.expand,
                        children: [
                          FittedBox(
                            fit: BoxFit.cover,
                            clipBehavior: Clip.hardEdge,
                            child: SizedBox(
                              width: 300,
                              height: 300 * c.value.aspectRatio,
                              child: CameraPreview(c),
                            ),
                          ),
                          // Plate-shaped guide.
                          Center(
                            child: FractionallySizedBox(
                              widthFactor: 0.8,
                              child: AspectRatio(
                                aspectRatio: 3,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.white, width: 3),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: c == null || reading ? null : _read,
              icon: reading
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.document_scanner_rounded),
              label: Text(reading ? "Reading…" : "Read plate"),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _plate,
              onChanged: (_) => setState(() {}),
              textCapitalization: TextCapitalization.characters,
              style: W.display(22),
              decoration: InputDecoration(
                labelText: "Number plate",
                hintText: "BR 10 AB 1234",
                helperText: _plate.text.isEmpty || ok
                    ? "Fix it if anything is wrong"
                    : "That doesn't look like a number plate yet",
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _note,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: "Note (optional)",
                hintText: "White Swift, Ola",
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: ok && !sending ? _send : null,
              icon: const Icon(Icons.send_rounded),
              label: Text(sending ? "Sending…" : "Send to my contacts"),
            ),
          ],
        ),
      ),
    );
  }
}
