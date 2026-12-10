import 'package:flutter_test/flutter_test.dart';
import 'package:wosafe/plate/plate.dart';

void main() {
  test('normal plates', () {
    expect(findPlate('BR10AB1234'), 'BR 10 AB 1234');
    expect(findPlate('MH12DE1433'), 'MH 12 DE 1433');
    expect(findPlate('DL 3C AB 1234'), 'DL 3C AB 1234');
    expect(findPlate('KA 05 M 9999'), 'KA 05 M 9999');
  });

  test('spaces, dashes, dots and lowercase', () {
    expect(findPlate('mh-12-de-1433'), 'MH 12 DE 1433');
    expect(findPlate('UP.32.AB.1234'), 'UP 32 AB 1234');
    expect(findPlate('TN 09   BX 4321'), 'TN 09 BX 4321');
  });

  test('OCR look-alikes fixed by position', () {
    expect(findPlate('BR1O AB 12З4'), 'BR 10 AB 1234');
    expect(findPlate('8R 10 A8 1234'), 'BR 10 AB 1234');
    expect(findPlate('MH I2 DE I4S3'), 'MH 12 DE 1453');
    expect(findPlate('KA O5 MZ 2O2O'), 'KA 05 MZ 2020');
  });

  test('BH series', () {
    expect(findPlate('22 BH 1234 AA'), '22 BH 1234 AA');
    expect(findPlate('22BH1234A'), '22 BH 1234 A');
    expect(findPlate('2Z 8H I234 AA'), '22 BH 1234 AA');
  });

  test('plate inside multiline OCR junk, including two-row plates', () {
    expect(
      findPlate('TAXI\nIND\nKA 01 AB 1234\nCall 9876543210\nDRIVE SAFE'),
      'KA 01 AB 1234',
    );
    expect(findPlate('Rapido\nWB 02\nAC 5678\n'), 'WB 02 AC 5678');
  });

  test('invalid state code and no plate', () {
    expect(findPlate('XX 10 AB 1234'), isNull);
    expect(findPlate('ZQ12AB1234'), isNull);
    expect(findPlate('HELLO WORLD 2024'), isNull);
    expect(findPlate(''), isNull);
    expect(findPlate('MH 12 DE 0000'), isNull);
  });

  test('looksLikePlate validates edits', () {
    expect(looksLikePlate('br 10 ab 1234'), isTrue);
    expect(looksLikePlate('22 BH 1234 AA'), isTrue);
    expect(looksLikePlate('BR 10 AB 123'), isFalse);
    expect(looksLikePlate('BR 1O AB 1234'), isFalse); // letter O typed
    expect(looksLikePlate('XX 10 AB 1234'), isFalse);
    expect(looksLikePlate(''), isFalse);
  });
}
