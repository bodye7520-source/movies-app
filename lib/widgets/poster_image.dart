import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

const posterPlaceholderAsset = 'assets/poster_placeholder.png';

/// Network poster with disk caching; falls back to the local placeholder
/// when the URL is empty or fails to load.
class PosterImage extends StatelessWidget {
  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;

  const PosterImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    final placeholder =
        Image.asset(posterPlaceholderAsset, width: width, height: height, fit: fit);
    if (url.isEmpty) return placeholder;
    return CachedNetworkImage(
      imageUrl: url,
      width: width,
      height: height,
      fit: fit,
      placeholder: (_, __) => const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      errorWidget: (_, __, ___) => placeholder,
    );
  }
}
