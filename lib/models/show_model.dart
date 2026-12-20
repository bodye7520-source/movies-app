class ShowModel {
  final int id;
  final String name;
  final String summary;
  final String imageUrl;
  final String? premiered;
  final double? rating;

  const ShowModel({
    required this.id,
    required this.name,
    required this.summary,
    required this.imageUrl,
    this.premiered,
    this.rating,
  });

  static const noDescription = 'No description available.';

  /// Parses a TVmaze API object.
  factory ShowModel.fromJson(Map<String, dynamic> json) {
    final image = json['image'] as Map<String, dynamic>?;
    final ratingMap = json['rating'] as Map<String, dynamic>?;
    final summary = cleanHtml((json['summary'] ?? '').toString());
    return ShowModel(
      id: json['id'] as int,
      name: (json['name'] ?? 'Untitled').toString(),
      summary: summary.isEmpty ? noDescription : summary,
      imageUrl: (image?['medium'] ?? image?['original'] ?? '').toString(),
      premiered: json['premiered']?.toString(),
      rating: (ratingMap?['average'] as num?)?.toDouble(),
    );
  }

  /// Parses the object written by [toJson] (used for favorites storage).
  factory ShowModel.fromStoredJson(Map<String, dynamic> json) => ShowModel(
        id: json['id'] as int,
        name: (json['name'] as String?) ?? 'Untitled',
        summary: (json['summary'] as String?) ?? noDescription,
        imageUrl: (json['imageUrl'] as String?) ?? '',
        premiered: json['premiered'] as String?,
        rating: (json['rating'] as num?)?.toDouble(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'summary': summary,
        'imageUrl': imageUrl,
        'premiered': premiered,
        'rating': rating,
      };

  /// Removes HTML tags and decodes the common HTML entities.
  static String cleanHtml(String input) {
    var text = input.replaceAll(RegExp(r'<[^>]*>'), '');
    text = text.replaceAllMapped(RegExp(r'&#(\d+);'), (m) {
      final code = int.tryParse(m.group(1)!);
      return code == null ? m.group(0)! : String.fromCharCode(code);
    });
    text = text
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&quot;', '"')
        .replaceAll('&apos;', "'")
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&amp;', '&');
    return text.trim();
  }
}
