import 'package:flutter/material.dart';
import '../models/show_model.dart';
import 'poster_image.dart';
import 'show_card.dart';

/// Poster tile for grids: the favorite button is stacked over the poster.
class ShowGridTile extends StatelessWidget {
  final ShowModel show;
  final VoidCallback onTap;
  final VoidCallback onRemoveFavorite;

  const ShowGridTile({
    super.key,
    required this.show,
    required this.onTap,
    required this.onRemoveFavorite,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(
            child: Stack(fit: StackFit.expand, children: [
              Hero(
                tag: posterHeroTag(show.id),
                child: PosterImage(url: show.imageUrl),
              ),
              Positioned(
                top: 4,
                right: 4,
                child: IconButton.filledTonal(
                  tooltip: 'Remove from favorites',
                  onPressed: onRemoveFavorite,
                  icon: Icon(Icons.favorite, color: colors.error),
                ),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              show.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
        ]),
      ),
    );
  }
}
