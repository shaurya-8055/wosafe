import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:wosafe/HiddenCamera/spy_check.dart';

void main() {
  test('brightSpots finds a glint in a dark frame and ignores the rest', () {
    const w = 120, h = 60;
    final y = Uint8List(w * h)..fillRange(0, w * h, 30);
    for (var r = 28; r < 34; r++) {
      for (var c = 88; c < 94; c++) {
        y[r * w + c] = 255;
      }
    }
    final s = brightSpots(y, w, h, w);
    expect(s, hasLength(1));
    expect(s.first.dx, closeTo(0.75, 0.05));
    expect(s.first.dy, closeTo(0.5, 0.05));
    expect(brightSpots(Uint8List(w * h), w, h, w), isEmpty);
  });

  test('toScreen rotates back-camera points and mirrors the front camera', () {
    expect(toScreen(const Offset(0, 0), 90, mirror: false), const Offset(1, 0));
    expect(toScreen(const Offset(1, 0), 90, mirror: false), const Offset(1, 1));
    expect(toScreen(const Offset(0, 0), 270, mirror: true), const Offset(1, 1));
  });

  test('subnetHosts lists the /24 without the phone itself', () {
    final h = subnetHosts('192.168.1.23');
    expect(h, hasLength(253));
    expect(h, isNot(contains('192.168.1.23')));
    expect(h.first, '192.168.1.1');
  });
}
