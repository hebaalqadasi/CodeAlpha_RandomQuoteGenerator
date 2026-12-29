import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dearly/core/theme/app_theme.dart';
import 'package:dearly/features/quotes/screens/quote_screen.dart';
import 'package:dearly/features/quotes/services/quote_service.dart';
import 'package:dearly/features/quotes/widgets/letter_widget.dart';
import 'package:dearly/features/quotes/widgets/new_quote_button.dart';

void main() {
  QuoteService createService({int count = 5}) {
    final service = QuoteService(random: Random(42));

    final quotes = List.generate(
      count,
      (index) => {
        'id': index + 1,
        'text': 'Quote number ${index + 1}',
        'author': 'Author ${index + 1}',
        'work': 'Test Book',
        'sourceUrl': 'https://example.com/book',
      },
    );

    service.loadFromJson(jsonEncode(quotes));

    return service;
  }

  Widget createApp(QuoteService service) {
    return MaterialApp(
      theme: AppTheme.lightTheme,

      home: QuoteScreen(quoteService: service, showSplash: false),
    );
  }

  Future<void> completeOpening(WidgetTester tester) async {
    await tester.pump();

    await tester.pump(const Duration(milliseconds: 700));

    await tester.pump(const Duration(milliseconds: 1950));

    await tester.pump();

    await tester.pump(const Duration(milliseconds: 1900));

    await tester.pumpAndSettle();
  }

  group('Dearly Quote Screen', () {
    testWidgets('Automatically displays a quote on startup', (tester) async {
      final service = createService();

      await tester.pumpWidget(createApp(service));

      await completeOpening(tester);

      expect(find.byType(LetterWidget), findsOneWidget);

      expect(find.text('New Quote'), findsOneWidget);

      expect(tester.takeException(), isNull);
    });

    testWidgets('Displays the author with the quote', (tester) async {
      final service = createService();

      await tester.pumpWidget(createApp(service));

      await completeOpening(tester);

      final letter = tester.widget<LetterWidget>(find.byType(LetterWidget));

      expect(letter.quote, isNotEmpty);

      expect(letter.author, isNotEmpty);

      expect(find.text(letter.quote), findsOneWidget);

      expect(find.text(letter.author), findsOneWidget);
    });

    testWidgets('New Quote displays a different quote', (tester) async {
      final service = createService();

      await tester.pumpWidget(createApp(service));

      await completeOpening(tester);

      final firstLetter = tester.widget<LetterWidget>(
        find.byType(LetterWidget),
      );

      await tester.tap(find.text('New Quote'));

      await tester.pump();

      await tester.pump(const Duration(milliseconds: 450));

      await tester.pump(const Duration(milliseconds: 100));

      await tester.pump();

      await tester.pump(const Duration(milliseconds: 1100));

      await tester.pumpAndSettle();

      final secondLetter = tester.widget<LetterWidget>(
        find.byType(LetterWidget),
      );

      expect(secondLetter.quote, isNot(firstLetter.quote));

      expect(tester.takeException(), isNull);
    });

    testWidgets('Disables the button with one available quote', (tester) async {
      final service = createService(count: 1);

      await tester.pumpWidget(createApp(service));

      await completeOpening(tester);

      final button = tester.widget<NewQuoteButton>(find.byType(NewQuoteButton));

      expect(button.onPressed, isNull);
    });
  });
}
