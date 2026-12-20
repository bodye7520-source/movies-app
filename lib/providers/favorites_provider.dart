import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/show_model.dart';
import 'preferences_provider.dart';

/// Favorite shows, stored as JSON in shared_preferences.
class FavoritesNotifier extends Notifier<List<ShowModel>> {
  static const _key = 'favorite_shows';

  @override
  List<ShowModel> build() {
    final raw = ref.watch(sharedPreferencesProvider).getString(_key);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) =>
              ShowModel.fromStoredJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return []; // corrupted data: start clean instead of crashing
    }
  }

  Future<void> toggle(ShowModel show) async {
    final exists = state.any((item) => item.id == show.id);
    state = exists
        ? state.where((item) => item.id != show.id).toList()
        : [...state, show];
    await ref.read(sharedPreferencesProvider).setString(
        _key, jsonEncode(state.map((e) => e.toJson()).toList()));
  }
}

final favoritesProvider =
    NotifierProvider<FavoritesNotifier, List<ShowModel>>(FavoritesNotifier.new);

/// Whether a single show is a favorite; widgets rebuild only when this
/// particular answer changes.
final isFavoriteProvider = Provider.family<bool, int>(
  (ref, id) => ref.watch(favoritesProvider.select((l) => l.any((s) => s.id == id))),
);
