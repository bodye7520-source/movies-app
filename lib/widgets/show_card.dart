import 'package:flutter/material.dart';
import '../models/show_model.dart';
import 'poster_image.dart';

/// Horizontal list card: poster, text details and a favorite button.
class ShowCard extends StatelessWidget {
  final ShowModel show;
  final VoidCallback onTap;
  final bool favorite;
  final VoidCallback onFavorite;

  const ShowCard({
    super.key,
    required this.show,
    required this.onTap,
    required this.favorite,
    required this.onFavorite,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Row(children: [
          SizedBox(
            width: 105,
            height: 140,
            child: Hero(
              tag: posterHeroTag(show.id),
              child: PosterImage(url: show.imageUrl),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    show.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(show.premiered ?? 'Release date unknown'),
                  const SizedBox(height: 8),
                  Text('Rating: ${show.rating?.toStringAsFixed(1) ?? 'N/A'}'),
                ],
              ),
            ),
          ),
          FavoriteButton(favorite: favorite, onPressed: onFavorite),
        ]),
      ),
    );
  }
}

/// Hero tag shared by the list poster and the details poster.
String posterHeroTag(int showId) => 'poster-$showId';

class FavoriteButton extends StatelessWidget {
  final bool favorite;
  final VoidCallback onPressed;

  const FavoriteButton({
    super.key,
    required this.favorite,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: favorite ? 'Remove from favorites' : 'Add to favorites',
      onPressed: onPressed,
      icon: Icon(
        favorite ? Icons.favorite : Icons.favorite_border,
        color: favorite ? Theme.of(context).colorScheme.error : null,
      ),
    );
  }
}
