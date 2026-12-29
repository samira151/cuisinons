import 'package:flutter/material.dart';

/// Affiche une image réseau avec gestion d'état de chargement, d'erreur
/// et étiquette d'accessibilité [Semantics].
class NetworkImageBox extends StatelessWidget {
  const NetworkImageBox({
    super.key,
    required this.url,
    required this.semanticLabel,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
  });

  final String url;
  final String semanticLabel;
  final BoxFit fit;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final placeholder = Container(
      width: width,
      height: height,
      color: colorScheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Icon(
        Icons.restaurant_rounded,
        color: colorScheme.onSurfaceVariant,
        size: 36,
      ),
    );

    if (url.trim().isEmpty) {
      return Semantics(
        image: true,
        label: semanticLabel,
        child: placeholder,
      );
    }

    return Semantics(
      image: true,
      label: semanticLabel,
      child: Image.network(
        url,
        width: width,
        height: height,
        fit: fit,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) {
            return child;
          }
          return Container(
            width: width,
            height: height,
            color: colorScheme.surfaceContainerHighest,
            alignment: Alignment.center,
            child: const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) => placeholder,
      ),
    );
  }
}
