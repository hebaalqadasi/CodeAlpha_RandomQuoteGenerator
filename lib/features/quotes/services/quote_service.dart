import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';

import '../models/quote_model.dart';

class QuoteService {
  static const String _assetPath = 'assets/data/quotes.json';

  final Random _random;

  final List<QuoteModel> _quotes = [];

  final List<QuoteModel> _remainingQuotes = [];

  QuoteModel? _lastQuote;

  Future<void>? _loadingFuture;

  QuoteService({Random? random}) : _random = random ?? Random();

  int get totalQuotes => _quotes.length;

  int get remainingQuotes => _remainingQuotes.length;

  bool get isLoaded => _quotes.isNotEmpty;

  bool get canChangeQuote => _quotes.length > 1;

  // Load the local JSON file once.
  Future<void> loadQuotes() {
    if (isLoaded) {
      return Future.value();
    }

    return _loadingFuture ??= _loadFromAssets();
  }

  Future<void> _loadFromAssets() async {
    try {
      final jsonString = await rootBundle.loadString(_assetPath);

      loadFromJson(jsonString);
    } finally {
      _loadingFuture = null;
    }
  }

  // Parse and validate the JSON data.
  void loadFromJson(String jsonString) {
    final dynamic decoded = jsonDecode(jsonString);

    if (decoded is! List) {
      throw const FormatException('Quotes must be a JSON array.');
    }

    final validQuotes = <QuoteModel>[];

    final usedIds = <int>{};

    final usedTexts = <String>{};

    for (final item in decoded) {
      if (item is! Map<String, dynamic>) {
        continue;
      }

      try {
        final quote = QuoteModel.fromJson(item);

        final normalizedText = _normalizeText(quote.text);

        if (usedIds.contains(quote.id) || usedTexts.contains(normalizedText)) {
          continue;
        }

        usedIds.add(quote.id);
        usedTexts.add(normalizedText);

        validQuotes.add(quote);
      } on FormatException {
        // Skip incomplete or invalid records.
        continue;
      }
    }

    if (validQuotes.isEmpty) {
      throw const FormatException('No valid quotes were found.');
    }

    _quotes
      ..clear()
      ..addAll(validQuotes);

    _remainingQuotes.clear();

    _lastQuote = null;

    _shuffleQuotes();
  }

  // Normalize text for duplicate detection.
  String _normalizeText(String text) {
    return text.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  }

  // Shuffle quotes before starting a new cycle.
  void _shuffleQuotes() {
    _remainingQuotes
      ..clear()
      ..addAll(_quotes)
      ..shuffle(_random);

    // Prevent immediate repetition between cycles.
    if (_remainingQuotes.length > 1 &&
        _lastQuote != null &&
        _remainingQuotes.last.id == _lastQuote!.id) {
      final repeatedQuote = _remainingQuotes.removeLast();

      _remainingQuotes.insert(0, repeatedQuote);
    }
  }

  // Return the next available quote.
  QuoteModel getNextQuote() {
    if (_quotes.isEmpty) {
      throw StateError('Quotes must be loaded first.');
    }

    if (_remainingQuotes.isEmpty) {
      _shuffleQuotes();
    }

    final quote = _remainingQuotes.removeLast();

    _lastQuote = quote;

    return quote;
  }
}
