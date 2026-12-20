import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/show_model.dart';
import '../providers/favorites_provider.dart';
import '../providers/shows_provider.dart';
import '../widgets/error_view.dart';
import '../widgets/poster_image.dart';
import '../widgets/show_card.dart';

/// Shows [initial] immediately when it was passed from the list; otherwise
/// (deep link, state restoration) the show is fetched by [id].
class DetailsScreen extends ConsumerWidget {
  final int id;
  final ShowModel? initial;

  const DetailsScreen({super.key, required this.id, this.initial});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Widget body;
    if (initial != null) {
      body = _DetailsBody(show: initial!);
    } else {
      body = ref.watch(showDetailsProvider(id)).when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => ErrorView(
              message: error.toString(),
              onRetry: () => ref.invalidate(showDetailsProvider(id)),
            ),
            data: (show) => _DetailsBody(show: show),
          );
    }
    return Scaffold(appBar: AppBar(title: const Text('Show Details')), body: body);
  }
}

class _DetailsBody extends ConsumerWidget {
  final ShowModel show;

  const _DetailsBody({required this.show});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFavorite = ref.watch(isFavoriteProvider(show.id));
    final textTheme = Theme.of(context).textTheme;
    return ListView(padding: const EdgeInsets.all(16), children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Hero(
          tag: posterHeroTag(show.id),
          child: PosterImage(url: show.imageUrl, height: 260, fit: BoxFit.contain),
        ),
      ),
      const SizedBox(height: 16),
      Text(show.name, style: textTheme.headlineSmall),
      const SizedBox(height: 8),
      Text('Premiered: ${show.premiered ?? 'Unknown'}'),
      Text('Rating: ${show.rating?.toStringAsFixed(1) ?? 'N/A'}'),
      const SizedBox(height: 16),
      Text(show.summary),
      const SizedBox(height: 20),
      FilledButton.icon(
        onPressed: () => ref.read(favoritesProvider.notifier).toggle(show),
        icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
        label: Text(isFavorite ? 'Remove from favorites' : 'Add to favorites'),
      ),
    ]);
  }
}
