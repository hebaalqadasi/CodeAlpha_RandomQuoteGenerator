import 'package:flutter_test/flutter_test.dart';

import 'package:dearly/main.dart';

import 'package:dearly/features/quotes/widgets/envelope_widget.dart';

void main() {
  testWidgets(
    'Dearly opens the envelope and displays the letter',
    (WidgetTester tester) async {
      await tester.pumpWidget(const DearlyApp());

      await tester.pump(
        const Duration(milliseconds: 500),
      );

      expect(
        find.text('New Quote'),
        findsOneWidget,
      );

      expect(
        find.text('You’ve got a letter.'),
        findsOneWidget,
      );

      final closedEnvelope =
          tester.widget<EnvelopeWidget>(
        find.byType(EnvelopeWidget),
      );

      expect(closedEnvelope.isOpen, isFalse);

      await tester.tap(
        find.text('New Quote'),
      );

      await tester.pump();

      await tester.pump(
        const Duration(milliseconds: 1800),
      );

      await tester.pump(
        const Duration(milliseconds: 150),
      );

      await tester.pump();

      await tester.pump(
        const Duration(milliseconds: 1900),
      );

      final openEnvelope =
          tester.widget<EnvelopeWidget>(
        find.byType(EnvelopeWidget),
      );

      expect(openEnvelope.isOpen, isTrue);

      expect(
        find.text('Know your own happiness.'),
        findsOneWidget,
      );

      expect(
        find.text('Jane Austen'),
        findsOneWidget,
      );

      expect(
        tester.takeException(),
        isNull,
      );
    },
  );
}