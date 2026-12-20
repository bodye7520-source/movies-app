import 'package:dio/dio.dart';
import '../models/show_model.dart';

/// Error with a message that is safe to show to the user.
class ShowException implements Exception {
  final String message;
  const ShowException(this.message);

  @override
  String toString() => message;
}

class ShowService {
  ShowService({Dio? dio})
      : _dio = dio ??
            Dio(BaseOptions(
              baseUrl: 'https://api.tvmaze.com',
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 15),
            ));

  final Dio _dio;

  /// One page (about 250 shows) of the catalog. Returns an empty list when
  /// the page does not exist (TVmaze answers 404 past the last page).
  Future<List<ShowModel>> fetchShows({int page = 0}) async {
    try {
      final response = await _dio
          .get<List<dynamic>>('/shows', queryParameters: {'page': page});
      return _parseShows(response.data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return [];
      throw _toException(e);
    }
  }

  Future<List<ShowModel>> searchShows(String query) async {
    final q = query.trim();
    if (q.isEmpty) return [];
    try {
      final response = await _dio
          .get<List<dynamic>>('/search/shows', queryParameters: {'q': q});
      return (response.data ?? [])
          .map((item) => ShowModel.fromJson(
              (item as Map<String, dynamic>)['show'] as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _toException(e);
    }
  }

  Future<ShowModel> fetchShow(int id) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/shows/$id');
      return ShowModel.fromJson(response.data!);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const ShowException('This show could not be found.');
      }
      throw _toException(e);
    }
  }

  List<ShowModel> _parseShows(List<dynamic>? data) => (data ?? [])
      .map((item) => ShowModel.fromJson(item as Map<String, dynamic>))
      .toList();

  ShowException _toException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionError:
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ShowException(
            'No internet connection. Check your network and try again.');
      default:
        return const ShowException(
            'Something went wrong while loading data. Please try again.');
    }
  }
}
