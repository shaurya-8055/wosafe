import 'dart:typed_data';

// Web stand-in for on_device.dart: browsers can't run the native models, so
// the auto-alert screen shows its UI and reports that the AI needs the app.
const _why = 'On-device AI needs the Android app';

class SoundAi {
  static const sampleRate = 16000;
  static const window = 15600;
  List<String> get labels => const [];
  static Future<SoundAi> load() => throw UnsupportedError(_why);
  Future<List<double>> scores(List<double> samples) async => const [];
  Future<void> close() async {}
}

class KeywordAi {
  static Future<KeywordAi> load(int sampleRate) => throw UnsupportedError(_why);
  Future<String?> feed(Uint8List pcm16) async => null;
  Future<void> dispose() async {}
}
