import 'package:flutter_test/flutter_test.dart';
import 'package:movies_app/models/show_model.dart';

void main() {
  group('ShowModel.fromJson', () {
    test('parses a full TVmaze object and cleans the summary', () {
      final show = ShowModel.fromJson({
        'id': 1,
        'name': 'Under the Dome',
        'summary': '<p>Tom &amp; Jerry &quot;live&quot; here.</p>',
        'image': {'medium': 'https://example.com/m.jpg'},
        'premiered': '2013-06-24',
        'rating': {'average': 6.5},
      });
      expect(show.id, 1);
      expect(show.name, 'Under the Dome');
      expect(show.summary, 'Tom & Jerry "live" here.');
      expect(show.imageUrl, 'https://example.com/m.jpg');
      expect(show.premiered, '2013-06-24');
      expect(show.rating, 6.5);
    });

    test('handles null image, summary and rating', () {
      final show = ShowModel.fromJson({
        'id': 2,
        'name': null,
        'summary': null,
        'image': null,
        'rating': {'average': null},
      });
      expect(show.name, 'Untitled');
      expect(show.summary, ShowModel.noDescription);
      expect(show.imageUrl, '');
      expect(show.rating, isNull);
      expect(show.premiered, isNull);
    });

    test('round-trips through toJson / fromStoredJson', () {
      const original = ShowModel(
        id: 3,
        name: 'Show',
        summary: 'Text',
        imageUrl: 'u',
        premiered: '2020-01-01',
        rating: 8,
      );
      final copy = ShowModel.fromStoredJson(original.toJson());
      expect(copy.toJson(), original.toJson());
    });
  });
}
