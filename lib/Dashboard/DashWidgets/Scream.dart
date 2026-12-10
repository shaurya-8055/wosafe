import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:wosafe/theme.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:audio_streamer/audio_streamer.dart';
import 'package:wosafe/ai/danger_sounds.dart';
import 'package:wosafe/ai/sound_ai.dart';
import 'package:vosk_flutter_service/vosk_flutter_service.dart';
import 'package:wosafe/sos.dart';
import 'package:wosafe/sos_countdown.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wosafe/Dashboard/ContactScreens/phonebook_view.dart';

class Scream extends StatefulWidget {
  const Scream({Key? key}) : super(key: key);

  @override
  _ScreamState createState() => _ScreamState();
}

class _ScreamState extends State<Scream> {
  StreamSubscription<List<double>>? _audio;
  bool _isRecording = false;
  // bool shakeDetector = false;
  List<String> numbers = [];

  checkGetHomeActivated() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (prefs.getBool("_isRecording") == true) {
      changeStateOfHomeSafe(true);
    }
    if (mounted) {
      setState(() {
        _isRecording = prefs.getBool("_isRecording") ?? false;
      });
    }
  }

  Future<void> changeStateOfHomeSafe(bool value) async {
    toast(value ? "Scream alert is on" : "Scream alert is off");
    SharedPreferences prefs = await SharedPreferences.getInstance();

    setState(() {
      _isRecording = value;
      prefs.setBool("_isRecording", value);
      if (_isRecording) {
        start();
      } else {
        stop();
      }
    });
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

  @override
  void dispose() {
    _audio?.cancel();
    _ai?.close();
    _vosk?.dispose();
    level.dispose();
    heard.dispose();
    super.dispose();
  }

  DateTime _lastAlert = DateTime.fromMillisecondsSinceEpoch(0);

  SoundAi? _ai;
  DangerDecider? _decider;
  Future<int>? _rate;
  final _buf = <double>[];
  int _fresh = 0; // 16 kHz samples since the last inference
  bool _busy = false;
  final level = ValueNotifier<double>(0); // 0..1 for the sound bar
  final heard = ValueNotifier<String>("");

  void onData(List<double> chunk) async {
    level.value = barLevel(chunk);
    final rate = await (_rate ??= AudioStreamer().actualSampleRate);
    final s16k = resample(chunk, rate, SoundAi.sampleRate);
    _listen(s16k);
    _buf.addAll(s16k);
    _fresh += chunk.length * SoundAi.sampleRate ~/ rate;
    if (_buf.length > SoundAi.window) {
      _buf.removeRange(0, _buf.length - SoundAi.window);
    }
    // About every 0.5 s on the last 0.975 s (overlapping windows).
    if (_busy || _buf.length < SoundAi.window || _fresh < SoundAi.sampleRate ~/ 2) {
      return;
    }
    _fresh = 0;
    _busy = true;
    try {
      final ai = _ai!;
      final scores = await ai.scores(_buf);
      if (!mounted) return;
      final (i, p) = top(scores);
      debugPrint(windowLog(ai.labels, scores));
      final danger = _decider!.add(scores);
      final d = _decider!.last!;
      heard.value = "Hearing: ${ai.labels[i]} ${(p * 100).round()}%\n"
          "Danger: ${d.name} ${(d.score * 100).round()}%";
      if (danger != null) _alert(alertReason(danger), alertSms(danger));
    } finally {
      _busy = false;
    }
  }

  // Shared by sounds and keywords. 60s cooldown so one scream sends one
  // alert, not one per window.
  Future<void> _alert(String reason, String sms) async {
    final now = DateTime.now();
    if (!mounted || now.difference(_lastAlert) <= const Duration(seconds: 60)) {
      return;
    }
    _lastAlert = now;
    if (await sosCountdown(context, reason)) sendSosSms(sms);
  }

  Recognizer? _vosk;
  Future<void>? _voskLoading; // loads once; a failure needs an app restart
  Future<void> _voskQueue = Future.value();

  /// Feeds the same 16 kHz samples to Vosk (one mic stream for both models).
  /// Calls are chained so audio reaches the recognizer in order.
  void _listen(List<double> s16k) {
    final vosk = _vosk;
    if (vosk == null || s16k.isEmpty) return;
    final pcm = Int16List(s16k.length);
    for (var i = 0; i < pcm.length; i++) {
      pcm[i] = (s16k[i] * 32767).round().clamp(-32768, 32767);
    }
    _voskQueue = _voskQueue.then((_) async {
      // Only final results: grammar-mode partials flip-flop as more audio
      // arrives; a final comes ~0.5 s after the speaker pauses.
      if (!await vosk.acceptWaveformBytes(pcm.buffer.asUint8List())) return;
      final k = keywordIn(await vosk.getResult());
      if (k != null) _alert(keywordReason(k), keywordSms(k));
    }).catchError((Object e) => debugPrint('Vosk error: $e'));
  }

  /// Loads the offline Hindi keyword model. Failure only disables keywords;
  /// the sound alert keeps working.
  Future<void> _loadVosk() async {
    try {
      final plugin = VoskFlutterPlugin.instance();
      final path = await ModelLoader().loadFromAssets(
        'assets/models/vosk-model-small-hi-0.22.zip',
      );
      _vosk = await plugin.createRecognizer(
        model: await plugin.createModel(path),
        sampleRate: SoundAi.sampleRate,
        grammar: keywordGrammar,
      );
    } catch (e) {
      debugPrint('Keyword model failed to load: $e');
    }
  }

  void onError(Object error) {
    debugPrint('Audio stream error: $error');
    if (mounted) changeStateOfHomeSafe(false);
  }

  void start() async {
    if (!await Permission.microphone.request().isGranted) {
      toast("Allow the microphone to use scream alert", bad: true);
      if (mounted) changeStateOfHomeSafe(false);
      return;
    }
    try {
      _ai ??= await SoundAi.load();
    } catch (e) {
      debugPrint('Sound AI failed to load: $e');
      toast("Could not start the sound AI", bad: true);
      if (mounted) changeStateOfHomeSafe(false);
      return;
    }
    if (!mounted || !_isRecording || _audio != null) return;
    _voskLoading ??= _loadVosk(); // not awaited: first run unzips ~43 MB, sounds work meanwhile
    _decider = DangerDecider(_ai!.labels);
    _buf.clear();
    _fresh = 0;
    _rate = null;
    AudioStreamer().sampleRate = SoundAi.sampleRate;
    _audio = AudioStreamer().audioStream.listen(onData, onError: onError);
  }

  void stop() {
    _audio?.cancel();
    _audio = null;
    level.value = 0;
    heard.value = "";
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
      child: Tile(
        color: W.blush,
        onTap: () => showModelSafeHome(_isRecording),
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            const IconBadge("assets/scream.png", size: 46),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Scream alert",
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                  const Text(
                    "Texts your contacts if it hears a scream or danger",
                    style: TextStyle(color: W.inkSoft, fontSize: 13.5),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: _isRecording ? W.coral : Colors.white.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _isRecording ? "On" : "Off",
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5,
                  color: _isRecording ? Colors.white : W.inkSoft,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> showModelSafeHome(bool _) async {
    final contacts = await getSOSNumbers();
    if (!mounted) return;
    showSheet(
      context,
      title: "Scream alert",
      hint:
          "An AI model on your phone listens for screams, shouting, crying, glass breaking, gunshots and car alarms. It also listens for the word 'Bachao'. If it hears one, wosafe texts your location to everyone below. Nothing is recorded or uploaded. At most once a minute, and only while wosafe is open.",
      builder: (c, set) => ListView(
        shrinkWrap: true,
        children: [
          Tile(
            color: _isRecording ? W.blush : Colors.white,
            padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
            child: Row(
              children: [
                const IconBadge("assets/scream.png", size: 44),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    _isRecording ? "Listening for danger sounds" : "Scream alert is off",
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
                Switch(
                  value: _isRecording,
                  onChanged: contacts.isEmpty
                      ? null
                      : (v) async {
                          await changeStateOfHomeSafe(v);
                          set(() {});
                        },
                ),
              ],
            ),
          ),
          if (_isRecording) ...[
            const SizedBox(height: 12),
            ValueListenableBuilder<double>(
              valueListenable: level,
              builder: (_, f, __) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Sound level",
                    style: TextStyle(fontWeight: FontWeight.w600, color: W.inkSoft),
                  ),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: f,
                    minHeight: 10,
                    color: f >= 0.9 ? W.coral : W.lavenderDeep,
                    backgroundColor: Colors.white,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            ValueListenableBuilder<String>(
              valueListenable: heard,
              builder: (_, h, __) => Text(
                h.isEmpty ? "Starting the sound AI..." : h,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              "It checks the sound twice a second. If it hears danger in 2 of 3 checks, the alert starts.",
              style: TextStyle(color: W.inkSoft, fontSize: 12.5),
            ),
          ],
          const SizedBox(height: 20),
          const Text(
            "Who gets the alert",
            style: TextStyle(fontWeight: FontWeight.w700, color: W.inkSoft),
          ),
          const SizedBox(height: 10),
          if (contacts.isEmpty)
            _addContactsFirst(c)
          else
            for (final e in contacts) ContactRow(e),
        ],
      ),
    );
  }

  Widget _addContactsFirst(BuildContext sheet) => Tile(
    color: W.butter,
    onTap: () {
      Navigator.pop(sheet);
      Navigator.push(context, MaterialPageRoute(builder: (_) => const PhoneBook()));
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

  Future<List<String>> getSOSNumbers() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    numbers = prefs.getStringList("numbers") ?? [];

    return numbers;
  }
}
