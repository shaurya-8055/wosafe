import 'dart:convert';
import 'dart:math';

/// Pure-Dart half of the sound AI (no Flutter/tflite), so it is unit-testable.

/// YAMNet display name -> (countdown title, phrase for the SMS).
const dangerSounds = <String, (String, String)>{
  'Screaming': ('Scream', 'a scream'),
  'Shout': ('Shouting', 'shouting'),
  'Yell': ('Yelling', 'yelling'),
  'Crying, sobbing': ('Crying', 'crying'),
  'Children shouting': ('Shouting', 'shouting'),
  'Wail, moan': ('Wailing', 'someone wailing'),
  'Gunshot, gunfire': ('Gunshot', 'a gunshot'),
  'Glass': ('Glass breaking', 'glass breaking'),
  'Smash, crash': ('Crash', 'a crash'),
  'Breaking': ('Breaking', 'something breaking'),
  'Car alarm': ('Car alarm', 'a car alarm'),
};

String alertReason(String label) => '${dangerSounds[label]!.$1} heard';
String alertSms(String label) =>
    'SOS! wosafe heard ${dangerSounds[label]!.$2} near me. Please help.';

/// Parses yamnet_class_map.csv (index,mid,display_name) into display names,
/// in index order. Handles quoted names with commas ("Crying, sobbing").
List<String> parseLabels(String csv) => [
  for (final line in csv.split('\n').skip(1).map((l) => l.trim()))
    if (line.isNotEmpty) _thirdField(line),
];

String _thirdField(String line) {
  final rest = line.substring(line.indexOf(',', line.indexOf(',') + 1) + 1);
  return rest.startsWith('"')
      ? rest.substring(1, rest.lastIndexOf('"')).replaceAll('""', '"')
      : rest;
}

/// Index and score of the highest score.
(int, double) top(List<double> scores) {
  var best = 0;
  for (var i = 1; i < scores.length; i++) {
    if (scores[i] > scores[best]) best = i;
  }
  return (best, scores[best]);
}

/// Vocal distress classes. YAMNet often files a shouted word under Speech
/// with these as weak runners-up, so their scores are summed as one group.
const vocalDanger = {
  'Shout',
  'Yell',
  'Children shouting',
  'Screaming',
  'Crying, sobbing',
  'Wail, moan',
};

// ponytail: 0.15 (vocal sum) and 0.2 (other sounds) are tuned from a single
// phone; retune on more devices (raise if it fires on TV/talk, lower if it
// misses real shouts).
const vocalThreshold = 0.15;
const soundThreshold = 0.2;

double vocalSum(List<String> labels, List<double> scores) {
  var sum = 0.0;
  for (var i = 0; i < scores.length && i < labels.length; i++) {
    if (vocalDanger.contains(labels[i])) sum += scores[i];
  }
  return sum;
}

/// Strongest danger evidence in one window, fired or not: [label] keys
/// [dangerSounds] for the alert text, [name] is for the UI, [hit] means it is
/// over its threshold. Vocal group vs best other sound: whichever is closer to
/// (or further over) its threshold wins.
typedef Danger = ({String label, String name, double score, bool hit});

Danger dangerOf(List<String> labels, List<double> scores) {
  final vocal = <int>[];
  var sound = -1;
  for (var i = 0; i < scores.length && i < labels.length; i++) {
    if (vocalDanger.contains(labels[i])) {
      vocal.add(i);
    } else if (dangerSounds.containsKey(labels[i]) &&
        (sound < 0 || scores[i] > scores[sound])) {
      sound = i;
    }
  }
  vocal.sort((a, b) => scores[b].compareTo(scores[a]));
  final sum = vocalSum(labels, scores);
  final other = sound < 0 ? 0.0 : scores[sound];
  if (vocal.isNotEmpty && sum / vocalThreshold >= other / soundThreshold) {
    final names = [
      labels[vocal.first],
      if (vocal.length > 1 && scores[vocal[1]] >= 0.01) labels[vocal[1]],
    ];
    return (
      label: labels[vocal.first],
      name: names.join(' + '),
      score: sum,
      hit: sum >= vocalThreshold,
    );
  }
  if (sound < 0) return (label: '', name: 'none', score: 0.0, hit: false);
  return (
    label: labels[sound],
    name: labels[sound],
    score: other,
    hit: other >= soundThreshold,
  );
}

/// One logcat line per window: top 3 classes and the vocal-group sum.
String windowLog(List<String> labels, List<double> scores) {
  final idx = List.generate(min(labels.length, scores.length), (i) => i)
    ..sort((a, b) => scores[b].compareTo(scores[a]));
  String f(double v) => v.toStringAsFixed(2).replaceFirst(RegExp(r'^0'), '');
  final top3 = [for (final i in idx.take(3)) '${labels[i]} ${f(scores[i])}'];
  return 'wosafe-ai: ${top3.join(' | ')} | vocal ${f(vocalSum(labels, scores))}';
}

/// Fires when danger is over its threshold in 2 of the last 3 windows, so one
/// stray frame doesn't send an SOS.
class DangerDecider {
  final List<String> labels;
  DangerDecider(this.labels);

  final _recent = <bool>[];

  /// Evidence from the last [add], for the live UI line.
  Danger? last;

  /// Feeds one window's scores; returns the danger label that fired, or null.
  String? add(List<double> scores) {
    final d = last = dangerOf(labels, scores);
    _recent.add(d.hit);
    if (_recent.length > 3) _recent.removeAt(0);
    if (!d.hit || _recent.where((h) => h).length < 2) return null;
    _recent.clear(); // a fresh 2-of-3 is needed before firing again
    return d.label;
  }
}

/// Linear resample to [to] Hz.
/// ponytail: no anti-alias filter when downsampling 44.1/48 kHz; add a
/// low-pass if accuracy suffers on iOS (which ignores the 16 kHz request).
List<double> resample(List<double> x, int from, int to) {
  if (from == to || x.isEmpty) return x;
  final n = x.length * to ~/ from;
  return List.generate(n, (i) {
    final pos = i * from / to;
    final j = pos.floor();
    final k = min(j + 1, x.length - 1);
    return x[j] + (x[k] - x[j]) * (pos - j);
  });
}

/// Loudness of a chunk mapped to 0..1 for the sound bar (-60 dBFS .. 0 dBFS).
double barLevel(List<double> x) {
  if (x.isEmpty) return 0;
  var sum = 0.0;
  for (final v in x) {
    sum += v * v;
  }
  final rms = sqrt(sum / x.length);
  if (rms <= 0) return 0;
  return ((20 * log(rms) / ln10 + 60) / 60).clamp(0.0, 1.0);
}

/// Spoken keywords -> name shown in the countdown and SMS. Devanagari forms
/// are the exact words in vosk-model-small-hi-0.22's vocabulary (it has no
/// Latin words); Latin forms only matter if the model is ever swapped.
const keywords = {
  'बचाओ': 'Bachao',
  'बचाओं': 'Bachao',
  'हेल्प': 'Help',
  'bachao': 'Bachao',
  'bachaao': 'Bachao',
  'help': 'Help',
};

/// Vosk grammar: only the in-vocabulary keywords, plus [unk] for all else.
const keywordGrammar = ['बचाओ', 'बचाओं', 'हेल्प', '[unk]'];

/// The keyword name in a Vosk result/partial JSON ({"text": ...} or
/// {"partial": ...}), or null when none was said.
String? keywordIn(String voskJson) {
  Object? j;
  try {
    j = jsonDecode(voskJson);
  } on FormatException {
    return null;
  }
  if (j is! Map) return null;
  final text = j['text'] ?? j['partial'];
  if (text is! String) return null;
  for (final w in text.toLowerCase().split(RegExp(r'\s+'))) {
    if (keywords[w] case final k?) return k;
  }
  return null;
}

bool isKeyword(String voskResultJson) => keywordIn(voskResultJson) != null;

String keywordReason(String k) => '"$k" heard';
String keywordSms(String k) =>
    'SOS! I shouted "$k" and wosafe heard it. Please help.';
