import 'package:flutter_test/flutter_test.dart';

import 'package:dearly/main.dart';

void main() {
  testWidgets('Dearly displays the main screen', (tester) async {
    await tester.pumpWidget(const DearlyApp());

    await tester.pumpAndSettle();

    expect(find.text('New Quote'), findsOneWidget);

    expect(find.text('You’ve got a letter.'), findsOneWidget);
  });
}
