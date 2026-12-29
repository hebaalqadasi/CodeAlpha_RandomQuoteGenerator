import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dearly/features/quotes/services/quote_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late QuoteService service;

  const assetPath = 'assets/data/quotes.json';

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

  List<Map<String, dynamic>> generateQuotes(int count) {
    return List.generate(
      count,
      (index) => createQuote(index + 1, 'Quote number ${index + 1}'),
    );
  }

  group('Local Quote Collection', () {
    test('Loads all available local quotes', () async {
      final jsonString = await rootBundle.loadString(assetPath);

      final decoded = jsonDecode(jsonString) as List<dynamic>;

      await service.loadQuotes();

      expect(service.totalQuotes, decoded.length);
      expect(service.isLoaded, isTrue);
      expect(service.canChangeQuote, isTrue);
      expect(service.remainingQuotes, service.totalQuotes);
    });

    test('Contains at least 100 valid quotes', () async {
      await service.loadQuotes();

      expect(service.totalQuotes, greaterThanOrEqualTo(100));
    });

    test('Contains valid quote data and source URLs', () async {
      final jsonString = await rootBundle.loadString(assetPath);

      final quotes = jsonDecode(jsonString) as List<dynamic>;

      for (final quote in quotes) {
        expect(quote, isA<Map<String, dynamic>>());

        expect(quote['id'], isA<int>());
        expect(quote['id'], greaterThan(0));

        for (final field in ['text', 'author', 'work', 'sourceUrl']) {
          expect(quote[field], isA<String>());

          expect(
            (quote[field] as String).trim(),
            isNotEmpty,
            reason: 'Missing $field in quote ${quote['id']}',
          );
        }

        final sourceUrl = Uri.tryParse(quote['sourceUrl'] as String);

        expect(sourceUrl, isNotNull);
        expect(sourceUrl!.scheme, 'https');
        expect(sourceUrl.host, isNotEmpty);
      }
    });

    test('Contains no duplicate IDs or quote texts', () async {
      final jsonString = await rootBundle.loadString(assetPath);

      final quotes = jsonDecode(jsonString) as List<dynamic>;

      final ids = <int>{};
      final texts = <String>{};

      for (final quote in quotes) {
        final id = quote['id'] as int;

        final normalizedText = (quote['text'] as String)
            .trim()
            .toLowerCase()
            .replaceAll(RegExp(r'\s+'), ' ');

        expect(ids.add(id), isTrue, reason: 'Duplicate quote ID: $id');

        expect(
          texts.add(normalizedText),
          isTrue,
          reason: 'Duplicate quote text at ID: $id',
        );
      }

      expect(ids.length, quotes.length);
      expect(texts.length, quotes.length);
    });

    test('Displays all local quotes before repeating', () async {
      await service.loadQuotes();

      final displayedIds = <int>{};

      for (int i = 0; i < service.totalQuotes; i++) {
        final quote = service.getNextQuote();

        expect(
          displayedIds.add(quote.id),
          isTrue,
          reason: 'Quote ${quote.id} repeated within a cycle',
        );
      }

      expect(displayedIds.length, service.totalQuotes);
      expect(service.remainingQuotes, 0);
    });

    test('Does not reload quotes unnecessarily', () async {
      await service.loadQuotes();

      service.getNextQuote();

      final remainingBeforeReload = service.remainingQuotes;

      await service.loadQuotes();

      expect(service.remainingQuotes, remainingBeforeReload);
    });
  });

  group('QuoteService', () {
    test('Does not repeat quotes within a cycle', () {
      final quotes = generateQuotes(20);

      service.loadFromJson(jsonEncode(quotes));

      final displayedIds = <int>{};

      for (int i = 0; i < quotes.length; i++) {
        final quote = service.getNextQuote();

        expect(displayedIds.contains(quote.id), isFalse);

        displayedIds.add(quote.id);
      }

      expect(displayedIds.length, quotes.length);
      expect(service.remainingQuotes, 0);
    });

    test('Prevents repetition across multiple cycles', () {
      final quotes = generateQuotes(20);

      service.loadFromJson(jsonEncode(quotes));

      int? previousId;

      for (int i = 0; i < quotes.length * 5; i++) {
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
