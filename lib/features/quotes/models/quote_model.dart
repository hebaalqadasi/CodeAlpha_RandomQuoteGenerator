class QuoteModel {
  final int id;
  final String text;
  final String author;
  final String work;
  final String sourceUrl;

  const QuoteModel({
    required this.id,
    required this.text,
    required this.author,
    required this.work,
    required this.sourceUrl,
  });

  factory QuoteModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'];

    if (id is! int || id <= 0) {
      throw const FormatException('Invalid quote ID.');
    }

    final text = _readString(json, 'text');
    final author = _readString(json, 'author');
    final work = _readString(json, 'work');
    final sourceUrl = _readString(json, 'sourceUrl');

    final uri = Uri.tryParse(sourceUrl);

    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      throw const FormatException('Invalid quote source URL.');
    }

    return QuoteModel(
      id: id,
      text: text,
      author: author,
      work: work,
      sourceUrl: sourceUrl,
    );
  }

  static String _readString(Map<String, dynamic> json, String key) {
    final value = json[key];

    if (value is! String || value.trim().isEmpty) {
      throw FormatException('Invalid or missing field: $key');
    }

    return value.trim();
  }
}
