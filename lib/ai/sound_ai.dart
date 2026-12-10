import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:wosafe/ai/danger_sounds.dart';

/// On-device YAMNet sound classifier (521 AudioSet classes), fully offline.
/// Inference runs in a background isolate so the UI stays smooth.
class SoundAi {
  static const sampleRate = 16000;
  static const window = 15600; // 0.975 s at 16 kHz

  final Interpreter _interpreter;
  final IsolateInterpreter _isolate;
  final List<String> labels;
  final int _outputs;
  SoundAi._(this._interpreter, this._isolate, this.labels, this._outputs);

  static Future<SoundAi> load() async {
    final interpreter = await Interpreter.fromAsset('assets/ai/yamnet.tflite');
    // The TF Hub model takes a flat [15600] waveform; resize if this build differs.
    final input = interpreter.getInputTensors().first;
    if (input.shape.length != 1 || input.shape.first != window) {
      interpreter.resizeInputTensor(0, [window]);
      interpreter.allocateTensors();
    }
    final outputs = interpreter.getOutputTensors().first.shape.last;
    final isolate = await IsolateInterpreter.create(
      address: interpreter.address,
    );
    final labels = parseLabels(
      await rootBundle.loadString('assets/ai/yamnet_class_map.csv'),
    );
    return SoundAi._(interpreter, isolate, labels, outputs);
  }

  /// Scores (one per label) for the last [window] samples at 16 kHz, [-1, 1].
  Future<List<double>> scores(List<double> samples) async {
    final input = Float32List.fromList(
      samples.sublist(samples.length - window),
    );
    final out = Uint8List(_outputs * 4);
    await _isolate.run(input.buffer, out);
    return out.buffer.asFloat32List();
  }

  Future<void> close() async {
    await _isolate.close();
    _interpreter.close();
  }
}
