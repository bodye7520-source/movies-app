import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movies_app/services/show_service.dart';

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.handler);
  final ResponseBody Function(RequestOptions options) handler;

  @override
  Future<ResponseBody> fetch(RequestOptions options,
          Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async =>
      handler(options);

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(String body, [int status = 200]) => ResponseBody.fromString(
      body,
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

ShowService _service(ResponseBody Function(RequestOptions) handler) {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.tvmaze.com'))
    ..httpClientAdapter = _FakeAdapter(handler);
  return ShowService(dio: dio);
}

void main() {
  test('fetchShows parses a page of shows', () async {
    final service = _service((_) => _json('[{"id":1,"name":"A"},{"id":2,"name":"B"}]'));
    final shows = await service.fetchShows(page: 0);
    expect(shows.map((s) => s.name), ['A', 'B']);
  });

  test('fetchShows returns an empty list past the last page (404)', () async {
    final service = _service((_) => _json('{}', 404));
    expect(await service.fetchShows(page: 999), isEmpty);
  });

  test('fetchShows throws a ShowException on server errors', () async {
    final service = _service((_) => _json('{}', 500));
    expect(service.fetchShows(), throwsA(isA<ShowException>()));
  });

  test('searchShows unwraps the "show" field and skips empty queries', () async {
    final service = _service(
        (_) => _json('[{"score":1,"show":{"id":7,"name":"Found"}}]'));
    final results = await service.searchShows('found');
    expect(results.single.id, 7);
    expect(await service.searchShows('   '), isEmpty);
  });

  test('fetchShow reports a missing show', () async {
    final service = _service((_) => _json('{}', 404));
    expect(service.fetchShow(-1), throwsA(isA<ShowException>()));
  });
}
