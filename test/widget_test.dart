import 'package:flutter_test/flutter_test.dart';

import 'package:dearly/main.dart';
import 'package:dearly/features/quotes/widgets/envelope_widget.dart';

void main() {
  testWidgets('Dearly displays and opens the envelope', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const DearlyApp());

    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('New Quote'), findsOneWidget);

    expect(find.text('You’ve got a letter.'), findsOneWidget);

    expect(find.byType(EnvelopeWidget), findsOneWidget);

    final closedEnvelope = tester.widget<EnvelopeWidget>(
      find.byType(EnvelopeWidget),
    );

    expect(closedEnvelope.isOpen, isFalse);

    await tester.tap(find.text('New Quote'));

    await tester.pump();

    await tester.pump(const Duration(milliseconds: 2000));

    final openEnvelope = tester.widget<EnvelopeWidget>(
      find.byType(EnvelopeWidget),
    );

    expect(openEnvelope.isOpen, isTrue);
  });
}
