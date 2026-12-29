import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:dearly/features/quotes/services/quote_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late QuoteService service;

  setUp(() {
    service = QuoteService(random: Random(42));
  });

  Map<String, dynamic> createQuote(int id, String text) {
    return {
      'id': id,
      'text': text,
      'author': 'Test Author',
      'work': 'Test Book',
      'sourceUrl': 'https://example.com/book',
    };
  }

  group('QuoteService', () {
    test('Loads all 20 local quotes', () async {
      await service.loadQuotes();

      expect(service.totalQuotes, 20);
      expect(service.isLoaded, isTrue);
      expect(service.canChangeQuote, isTrue);
    });

    test('Does not repeat quotes within a cycle', () {
      final quotes = List.generate(
        20,
        (index) => createQuote(index + 1, 'Quote number $index'),
      );

      service.loadFromJson(jsonEncode(quotes));

      final displayedIds = <int>{};

      for (int i = 0; i < 20; i++) {
        final quote = service.getNextQuote();

        expect(displayedIds.contains(quote.id), isFalse);

        displayedIds.add(quote.id);
      }

      expect(displayedIds.length, 20);
      expect(service.remainingQuotes, 0);
    });

    test('Prevents repetition across multiple cycles', () {
      final quotes = List.generate(
        20,
        (index) => createQuote(index + 1, 'Quote number $index'),
      );

      service.loadFromJson(jsonEncode(quotes));

      int? previousId;

      for (int i = 0; i < 100; i++) {
        final quote = service.getNextQuote();

        expect(quote.id, isNot(previousId));

        previousId = quote.id;
      }
    });

    test('Removes duplicate IDs and texts', () {
      final quotes = [
        createQuote(1, 'Hello world'),
        createQuote(1, 'Different text'),
        createQuote(2, 'HELLO WORLD'),
        createQuote(3, '  Hello   world  '),
        createQuote(4, 'Another quote'),
      ];

      service.loadFromJson(jsonEncode(quotes));

      expect(service.totalQuotes, 2);
    });

    test('Skips invalid quote records', () {
      final quotes = [
        createQuote(1, 'Valid quote'),
        {'id': 2, 'text': ''},
        {'id': 3, 'author': 'Unknown'},
        null,
      ];

      service.loadFromJson(jsonEncode(quotes));

      expect(service.totalQuotes, 1);
    });

    test('Handles a single quote', () {
      service.loadFromJson(jsonEncode([createQuote(1, 'Only one quote')]));

      expect(service.canChangeQuote, isFalse);

      expect(service.getNextQuote().id, 1);
      expect(service.getNextQuote().id, 1);
    });

    test('Alternates correctly with two quotes', () {
      service.loadFromJson(
        jsonEncode([
          createQuote(1, 'First quote'),
          createQuote(2, 'Second quote'),
        ]),
      );

      int? previousId;

      for (int i = 0; i < 30; i++) {
        final quote = service.getNextQuote();

        expect(quote.id, isNot(previousId));

        previousId = quote.id;
      }
    });

    test('Rejects an empty quote list', () {
      expect(() => service.loadFromJson('[]'), throwsFormatException);
    });

    test('Rejects invalid JSON', () {
      expect(() => service.loadFromJson('Invalid JSON'), throwsFormatException);
    });

    test('Rejects an invalid JSON structure', () {
      expect(() => service.loadFromJson('{}'), throwsFormatException);
    });

    test('Requires loading before requesting quotes', () {
      expect(() => service.getNextQuote(), throwsStateError);
    });
  });
}
