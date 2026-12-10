/// Finding Indian vehicle registration numbers in OCR text. Pure Dart so it
/// can be unit-tested (test/plate_test.dart).
library;

const _states = {
  'AN', 'AP', 'AR', 'AS', 'BR', 'CG', 'CH', 'DD', 'DL', 'DN', 'GA', 'GJ',
  'HP', 'HR', 'JH', 'JK', 'KA', 'KL', 'LA', 'LD', 'MH', 'ML', 'MN', 'MP',
  'MZ', 'NL', 'OD', 'OR', 'PB', 'PY', 'RJ', 'SK', 'TG', 'TN', 'TR', 'TS',
  'UA', 'UK', 'UP', 'WB',
};

// OCR look-alikes, fixed by slot: a letter in a digit slot and vice versa.
const _toDigit = {
  'O': '0', 'Q': '0', 'D': '0', 'I': '1', 'L': '1', 'Z': '2', 'S': '5',
  'B': '8', 'G': '6', 'З': '3', // Cyrillic Ze
};
const _toLetter = {'0': 'O', '1': 'I', '2': 'Z', '5': 'S', '8': 'B', '6': 'G'};
final _digit = RegExp(r'^[0-9]$');
final _letter = RegExp(r'^[A-Z]$');

/// Cuts [s] into slots of the given (length, isDigit) and fixes look-alikes.
/// Returns the slots and how many characters were fixed, or null.
(List<String>, int)? _slots(String s, List<(int, bool)> spec) {
  final out = <String>[];
  var at = 0, fixes = 0;
  for (final (len, digits) in spec) {
    var slot = '';
    for (final c in s.substring(at, at + len).split('')) {
      if ((digits ? _digit : _letter).hasMatch(c)) {
        slot += c;
        continue;
      }
      final fixed = (digits ? _toDigit : _toLetter)[c];
      if (fixed == null) return null;
      slot += fixed;
      fixes++;
    }
    out.add(slot);
    at += len;
  }
  return (out, fixes);
}

/// Best reading of a compact (no spaces) string as a whole plate:
/// the formatted plate and a score (lower is more likely).
(String, int)? _parse(String s) {
  (String, int)? best;
  void consider(String plate, int fixes, int penalty) {
    // ponytail: max 3 fixed characters keeps junk text out; tune with real photos.
    if (fixes > 3) return;
    if (best == null || fixes + penalty < best!.$2) best = (plate, fixes + penalty);
  }

  // Normal: state, RTO, series, number. e.g. MH 12 DE 1433, DL 3C AB 1234.
  for (final rto in [2, 1]) {
    final series = s.length - 6 - rto;
    if (series < 0 || series > 3) continue;
    final r = _slots(s, [(2, false), (rto, true), (series, false), (4, true)]);
    if (r == null) continue;
    final ([st, no, se, num], fixes) = r;
    if (!_states.contains(st) || num == '0000') continue;
    final plate = st == 'DL' && no.length == 1 && se.length >= 2
        ? 'DL $no${se[0]} ${se.substring(1)} $num' // Delhi: "3C" = district + class
        : [st, no, if (se.isNotEmpty) se, num].join(' ');
    // Most RTO codes are two digits; a single one is usually a misread.
    consider(plate, fixes, rto == 1 && st != 'DL' ? 2 : 0);
  }

  // BH series: year, BH, number, 1-2 letters. e.g. 22 BH 1234 AA.
  if (s.length == 9 || s.length == 10) {
    final r = _slots(s, [(2, true), (2, false), (4, true), (s.length - 8, false)]);
    if (r != null && r.$1[1] == 'BH' && r.$1[2] != '0000') {
      consider(r.$1.join(' '), r.$2, 0);
    }
  }
  return best;
}

String _compact(String s) => s.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9З]'), '');

/// The most likely Indian registration number in [ocrText], formatted like
/// "BR 10 AB 1234", or null. Plates may be split over lines (two-row plates).
String? findPlate(String ocrText) {
  final tokens = ocrText
      .toUpperCase()
      .split(RegExp(r'[^A-Z0-9З]+'))
      .where((t) => t.isNotEmpty)
      .toList();
  // ponytail: whole tokens only, so a plate glued to junk ("INDBR10AB1234")
  // is missed; add substring windows if real photos need it.
  (String, int)? best;
  for (var i = 0; i < tokens.length; i++) {
    var joined = '';
    for (var j = i; j < tokens.length; j++) {
      joined += tokens[j];
      if (joined.length > 11) break;
      final hit = _parse(joined);
      if (hit != null && (best == null || hit.$2 < best.$2)) best = hit;
    }
  }
  return best?.$1;
}

/// Whether a typed or edited plate is a valid registration number, exactly as
/// written (no look-alike fixes: the user can see what they typed).
bool looksLikePlate(String s) {
  final c = _compact(s);
  final p = _parse(c);
  return p != null && _compact(p.$1) == c;
}
