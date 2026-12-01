import 'package:flutter/material.dart';

import '../models/recipe.dart';

/// Фото рецепта. Если файла нет, показывает эмодзи на цветном фоне.
class RecipeImage extends StatelessWidget {
  const RecipeImage({
    super.key,
    required this.recipe,
    this.height,
    this.borderRadius = BorderRadius.zero,
  });

  final Recipe recipe;
  final double? height;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: Image.asset(
        recipe.imageAsset,
        height: height,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          height: height,
          alignment: Alignment.center,
          color: Theme.of(context).colorScheme.primaryContainer,
          child: Text(recipe.emoji, style: const TextStyle(fontSize: 56)),
        ),
      ),
    );
  }
}
