import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wosafe/sos_countdown.dart';

void main() {
  Future<bool?> run(WidgetTester t, Future<void> Function() act) async {
    bool? result;
    await t.pumpWidget(MaterialApp(
      home: Builder(
        builder: (c) => TextButton(
          onPressed: () async => result = await sosCountdown(c, "Test"),
          child: const Text("go"),
        ),
      ),
    ));
    await t.tap(find.text("go"));
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));
    await act();
    await t.pumpAndSettle();
    return result;
  }

  testWidgets('cancel does not send', (t) async {
    expect(await run(t, () => t.tap(find.text("Cancel, I'm safe"))), isFalse);
  });

  testWidgets('send now sends', (t) async {
    expect(await run(t, () => t.tap(find.text("Send now"))), isTrue);
  });

  testWidgets('doing nothing sends after 10 seconds', (t) async {
    expect(
      await run(t, () => t.pump(const Duration(seconds: 11))),
      isTrue,
    );
  });
}
