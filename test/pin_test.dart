import 'package:ammel/data.dart';
import 'package:ammel/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the child cannot leave without the PIN, and the parent can change it', (tester) async {
    tester.view.physicalSize = const Size(344, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const AmmelApp());
    Future<void> tap(String text) async {
      await tester.ensureVisible(find.text(text).first);
      await tester.tap(find.text(text).first);
      await tester.pumpAndSettle();
    }
    Future<void> type(String pin) async { for (final d in pin.split('')) { await tap(d); } await tester.pump(const Duration(seconds: 1)); await tester.pumpAndSettle(); }
    Future<void> phoneBack() async { await tester.binding.handlePopRoute(); await tester.pumpAndSettle(); }

    // Child chosen on the first screen
    await tap('Child');
    await phoneBack();
    expect(find.text('Parent PIN'), findsOneWidget);
    await type('9999');
    expect(find.text('Wrong PIN, try again'), findsOneWidget);
    expect(find.text('In this demo the PIN is 1234'), findsOneWidget);
    await phoneBack();
    expect(find.text('Who are you?'), findsOneWidget);
    await tap('Parent');
    for (final d in ['1', '2', '3']) {
      await tap(d);
    }
    await tester.tap(find.text('4'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Correct'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Who is using the app?'), findsOneWidget);

    // Phone handed over by the parent, after changing the PIN
    await tap('Parent');
    await tap('Profile');
    await tap('Change the PIN');
    await type('2580');
    await type('2580');
    expect(data.pin, '2580');
    await tap('Home');
    await tap('Adam');
    await tap('Give the phone to Adam');
    await phoneBack();
    expect(find.text('In this demo the PIN is 1234'), findsNothing);
    await type('1234');
    expect(find.text('Wrong PIN, try again'), findsOneWidget);
    await type('2580');
    expect(find.text('Give the phone to Adam'), findsOneWidget);
  });
}
