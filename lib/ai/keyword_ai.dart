import 'dart:typed_data';

import 'package:vosk_flutter_service/vosk_flutter_service.dart';
import 'package:wosafe/ai/danger_sounds.dart';

/// Offline Hindi keyword spotting (Vosk with a restricted grammar).
class KeywordAi {
  final Recognizer _recognizer;
  KeywordAi._(this._recognizer);

  static Future<KeywordAi> load(int sampleRate) async {
    final plugin = VoskFlutterPlugin.instance();
    final path = await ModelLoader().loadFromAssets(
      'assets/models/vosk-model-small-hi-0.22.zip',
    );
    return KeywordAi._(await plugin.createRecognizer(
      model: await plugin.createModel(path),
      sampleRate: sampleRate,
      grammar: keywordGrammar,
    ));
  }

  /// The keyword heard, once Vosk has a final result for this audio; else null.
  /// Only final results: grammar-mode partials flip-flop as more audio
  /// arrives; a final comes ~0.5 s after the speaker pauses.
  Future<String?> feed(Uint8List pcm16) async {
    if (!await _recognizer.acceptWaveformBytes(pcm16)) return null;
    return keywordIn(await _recognizer.getResult());
  }

  Future<void> dispose() => _recognizer.dispose();
}
