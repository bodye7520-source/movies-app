import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/show_model.dart';
import '../providers/favorites_provider.dart';
import 'show_card.dart';

/// A [ShowCard] wired to the app state: opens the details route and toggles
/// the favorite. Shared by the home list and the search results.
class ShowListEntry extends ConsumerWidget {
  final ShowModel show;

  const ShowListEntry({super.key, required this.show});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ShowCard(
      show: show,
      favorite: ref.watch(isFavoriteProvider(show.id)),
      onTap: () => context.push('/details/${show.id}', extra: show),
      onFavorite: () => ref.read(favoritesProvider.notifier).toggle(show),
    );
  }
}
