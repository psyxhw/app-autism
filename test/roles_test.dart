import 'package:ammel/data.dart';
import 'package:ammel/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> start(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    data.role = null;
    languageManager.value = 'en';
    await tester.pumpWidget(AmmelApp(key: UniqueKey()));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    if (f.evaluate().isEmpty) await tester.scrollUntilVisible(f, 200, scrollable: find.byType(Scrollable).last);
    await tester.ensureVisible(f.first);
    await tester.pumpAndSettle();
    await tester.tap(f.first);
    await tester.pumpAndSettle();
  }

  for (final size in const [Size(344, 720), Size(320, 560)]) {
    testWidgets('answers, advice, messages and visits pass between the three sides at $size', (tester) async {
      await start(tester, size);
      await tap(tester, find.text('Child'));
      await tap(tester, find.text('Adam'));
      final stars = data.children.first.stars;
      await tap(tester, find.text('How I feel'));
      await tap(tester, find.text('Angry'));
      expect(find.text('I feel:'), findsOneWidget);
      await tap(tester, find.byType(BackButton));
      await tap(tester, find.byType(BackButton));
      await tap(tester, find.text('My day'));
      await tap(tester, find.text('School'));
      expect(data.children.first.stars, stars + (data.children.first.day[2].done ? 1 : -1));
      await tap(tester, find.byType(BackButton));
      await tap(tester, find.text('I want'));
      await tap(tester, find.text('Food'));

      await start(tester, size);
      await tap(tester, find.text('Doctor'));
      expect(find.textContaining('Food'), findsWidgets);
      await tap(tester, find.text('Adam'));
      await tester.scrollUntilVisible(find.byType(TextField), 200, scrollable: find.byType(Scrollable).first);
      await tester.enterText(find.byType(TextField), 'New advice $size');
      await tap(tester, find.text('Send advice'));
      await tap(tester, find.byType(BackButton));
      await tap(tester, find.text('Messages'));
      await tap(tester, find.text('Parent of Adam'));
      await tester.enterText(find.byType(TextField), 'From doctor $size');
      await tap(tester, find.byIcon(Icons.send));

      await start(tester, size);
      await tap(tester, find.text('Parent'));
      await tap(tester, find.text('Adam'));
      await tester.scrollUntilVisible(find.text('New advice $size'), 200, scrollable: find.byType(Scrollable).first);
      await tap(tester, find.byType(BackButton));
      await tap(tester, find.text('Messages'));
      expect(find.text('From doctor $size'), findsOneWidget);
      await tap(tester, find.text('Visits'));
      final before = data.visits.length;
      await tap(tester, find.text('Ask for a visit'));
      await tap(tester, find.text('Send the request'));
      expect(data.visits.length, before + 1);

      await start(tester, size);
      await tap(tester, find.text('Doctor'));
      await tap(tester, find.text('Visits'));
      final open = data.visits.where((v) => !v.confirmed).length;
      await tap(tester, find.byIcon(Icons.check_circle));
      expect(data.visits.where((v) => !v.confirmed).length, open - 1);
    });

    testWidgets('game, calm, sign up and French at $size', (tester) async {
      await start(tester, size);
      await tap(tester, find.text('Child'));
      await tap(tester, find.text('Lina'));
      await tap(tester, find.text('Play'));
      for (var i = 0; i < 5; i++) {
        final target = tester.widgetList<Icon>(find.byType(Icon)).firstWhere((x) => x.size == 130).icon!;
        await tap(tester, find.byWidgetPredicate((w) => w is Icon && w.icon == target && w.size == 70));
      }
      expect(find.text('Well done!'), findsOneWidget);
      await tap(tester, find.byType(BackButton));
      await tester.scrollUntilVisible(find.text('Calm down'), 200, scrollable: find.byType(Scrollable).first);
      await tester.ensureVisible(find.text('Calm down'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Calm down'));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Breathe with the circle'), findsOneWidget);

      await start(tester, size);
      await tap(tester, find.text('Sign up'));
      for (final (i, x) in ['Nora', 'nora$size@ammel.app', 'pass'].indexed) {
        await tester.enterText(find.byType(TextField).at(i), x);
      }
      await tap(tester, find.text('Doctor'));
      await tap(tester, find.text('Create account'));
      await tap(tester, find.text('Continue'));
      await tap(tester, find.text('Return to login'));
      await tap(tester, find.text('Log in'));
      expect(find.text('My patients'), findsOneWidget);
      await tap(tester, find.text('Profile'));
      expect(find.text('Nora'), findsOneWidget);
      await tap(tester, find.text('Français'));
      expect(find.text('Mes patients'), findsOneWidget);
      await tap(tester, find.text('Changer'));
      expect(find.text('Qui utilise l’application ?'), findsOneWidget);
    });
  }
}
