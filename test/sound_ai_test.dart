import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:wosafe/ai/danger_sounds.dart';

void main() {
  final labels = parseLabels(
    File('assets/ai/yamnet_class_map.csv').readAsStringSync(),
  );
  List<double> win(Map<int, double> s) =>
      List.generate(labels.length, (i) => s[i] ?? 0.0);
  const scream = 11, glass = 435, speech = 0, music = 132;
  const shout = 6, yell = 9;

  test('parses the real label CSV, quoted names with commas included', () {
    expect(labels.length, 521);
    expect(labels[scream], 'Screaming');
    expect(labels[19], 'Crying, sobbing');
    expect(labels[421], 'Gunshot, gunfire');
    expect(labels[520], isNot(contains('\r')));
    for (final l in dangerSounds.keys) {
      expect(labels, contains(l));
    }
    expect(dangerSounds.keys, containsAll(vocalDanger));
    expect(parseLabels('index,mid,display_name\n0,/m/x,"A ""b"", c"\n'), [
      'A "b", c',
    ]);
  });

  test('danger in 2 of 3 windows fires', () {
    final d = DangerDecider(labels);
    expect(d.add(win({scream: 0.6})), isNull);
    expect(d.add(win({speech: 0.9})), isNull);
    // scream .4 is further over 0.15 than glass .5 is over 0.2
    expect(d.add(win({glass: 0.5, scream: 0.4})), 'Screaming');
    expect(d.add(win({glass: 0.5})), isNull);
    expect(d.add(win({glass: 0.25})), 'Glass');
  });

  test('a single spike does not fire', () {
    final d = DangerDecider(labels);
    expect(d.add(win({scream: 0.9})), isNull);
    expect(d.add(win({speech: 0.8})), isNull);
    expect(d.add(win({speech: 0.8})), isNull);
    expect(d.add(win({scream: 0.9})), isNull); // first spike is out of range
    expect(d.add(win({scream: 0.14})), isNull); // below threshold
    expect(d.add(win({glass: 0.19})), isNull); // below threshold
  });

  test('non-danger labels never fire', () {
    final d = DangerDecider(labels);
    for (var i = 0; i < 10; i++) {
      expect(d.add(win({speech: 0.95, music: 0.9})), isNull);
    }
  });

  test('shouted word filed under Speech fires via the vocal group', () {
    final d = DangerDecider(labels);
    final w = win({speech: 0.6, shout: 0.1, yell: 0.07});
    expect(d.add(w), isNull);
    expect(d.last!.name, 'Shout + Yell');
    expect(d.last!.score, closeTo(0.17, 1e-9));
    expect(d.add(w), 'Shout');
    expect(alertReason('Shout'), 'Shouting heard');
  });

  test('vocal sum just under 0.15 never fires', () {
    final d = DangerDecider(labels);
    for (var i = 0; i < 5; i++) {
      expect(d.add(win({speech: 0.8, shout: 0.08, yell: 0.06})), isNull);
    }
    expect(d.last!.hit, isFalse);
  });

  test('danger evidence and log line', () {
    expect(dangerOf(labels, win({glass: 0.12})).name, 'Glass');
    expect(dangerOf(labels, win({speech: 0.9})).score, 0);
    expect(
      windowLog(labels, win({speech: 0.61, shout: 0.1, yell: 0.07})),
      'wosafe-ai: Speech .61 | Shout .10 | Yell .07 | vocal .17',
    );
  });

  test('label-to-message mapping', () {
    expect(alertReason('Screaming'), 'Scream heard');
    expect(alertReason('Glass'), 'Glass breaking heard');
    expect(
      alertSms('Screaming'),
      'SOS! wosafe heard a scream near me. Please help.',
    );
    expect(alertSms('Gunshot, gunfire'), contains('a gunshot'));
  });

  test('spoken keyword in Vosk JSON', () {
    expect(isKeyword('{"text" : "बचाओ"}'), isTrue);
    expect(isKeyword('{"text" : "बचाओ बचाओ"}'), isTrue);
    expect(isKeyword('{"text" : "[unk]  बचाओं [unk]"}'), isTrue);
    expect(isKeyword('{"partial" : "हेल्प"}'), isTrue);
    expect(isKeyword(r'{"text": "  Bachao\n bachao "}'), isTrue);
    expect(isKeyword('{"text": "HELP"}'), isTrue);
    expect(keywordIn('{"text": "[unk] हेल्प"}'), 'Help');
    expect(keywordIn('{"text": "बचाओ"}'), 'Bachao');
    expect(isKeyword('{"text" : "[unk]"}'), isFalse);
    expect(isKeyword('{"text" : ""}'), isFalse);
    expect(isKeyword('{"partial" : ""}'), isFalse);
    expect(isKeyword('{"text": "helpful bachaoo"}'), isFalse);
    expect(isKeyword('not json'), isFalse);
    expect(isKeyword('[1]'), isFalse);
    // every grammar word except [unk] maps to a keyword
    expect(
      keywords.keys,
      containsAll(keywordGrammar.where((w) => w != '[unk]')),
    );
    expect(keywordReason('Bachao'), '"Bachao" heard');
    expect(keywordSms('Bachao'), contains('"Bachao"'));
  });

  test('resample and sound bar', () {
    expect(resample(List.filled(48000, 0.1), 48000, 16000).length, 16000);
    expect(resample([0.0, 1.0], 16000, 32000), [0.0, 0.5, 1.0, 1.0]);
    expect(barLevel(List.filled(100, 0.0)), 0);
    expect(barLevel(List.filled(100, 1.0)), 1);
  });
}
