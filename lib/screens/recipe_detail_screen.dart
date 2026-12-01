import 'package:flutter/material.dart';

import '../data/recipe_repository.dart';
import '../models/recipe.dart';
import '../services/auth_service.dart';
import '../widgets/recipe_image.dart';

/// Подробности рецепта: ингредиенты с пересчётом на порции и шаги с отметками.
class RecipeDetailScreen extends StatefulWidget {
  const RecipeDetailScreen({super.key, required this.recipeId});

  final String recipeId;

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  final _repo = RecipeRepository.instance;

  /// Выбранное число порций (null — как в рецепте).
  int? _servings;

  /// Номера шагов, которые пользователь отметил как выполненные.
  final Set<int> _doneSteps = {};

  /// Последняя версия рецепта: нужна, чтобы экран не мигал при удалении.
  Recipe? _lastRecipe;

  Future<void> _delete(Recipe recipe) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Удалить рецепт?'),
        content: Text('«${recipe.title}» будет удалён без возможности восстановления.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    await _repo.deleteRecipe(recipe.id);
    messenger.showSnackBar(
      SnackBar(content: Text('Рецепт «${recipe.title}» удалён')),
    );
  }

  void _toggleStep(int index) {
    setState(() {
      if (!_doneSteps.remove(index)) _doneSteps.add(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _repo,
      builder: (context, _) {
        final recipe = _repo.byId(widget.recipeId) ?? _lastRecipe;
        if (recipe == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Рецепт не найден')),
          );
        }
        _lastRecipe = recipe;
        return _buildContent(context, recipe);
      },
    );
  }

  Widget _buildContent(BuildContext context, Recipe recipe) {
    final theme = Theme.of(context);
    final uid = currentUid;
    final isFavorite = _repo.isFavorite(uid, recipe.id);
    final servings = _servings ?? recipe.servings;
    final factor = servings / recipe.servings;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Большое фото, которое при прокрутке сворачивается в панель.
          SliverAppBar(
            pinned: true,
            expandedHeight: 280,
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                tooltip: isFavorite ? 'Убрать из избранного' : 'В избранное',
                icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
                color: isFavorite ? Colors.pinkAccent : Colors.white,
                onPressed: () => _repo.toggleFavorite(uid, recipe.id),
              ),
              if (recipe.isOwnedBy(uid))
                IconButton(
                  tooltip: 'Удалить',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _delete(recipe),
                ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                recipe.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  RecipeImage(recipe: recipe),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0x66000000),
                          Color(0x00000000),
                          Color(0xAA000000),
                        ],
                        stops: [0, 0.4, 1],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            sliver: SliverList.list(
              children: [
                Text(recipe.description, style: theme.textTheme.bodyLarge),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _InfoChip(icon: Icons.timer_outlined, text: recipe.cookingTimeText),
                    _InfoChip(
                      icon: Icons.signal_cellular_alt,
                      text: recipe.difficulty.title,
                    ),
                    _InfoChip(
                      icon: Icons.category_outlined,
                      text: '${recipe.category.emoji} ${recipe.category.title}',
                    ),
                    if (!recipe.isBuiltIn)
                      const _InfoChip(icon: Icons.person_outline, text: 'Мой рецепт'),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: Text('Ингредиенты', style: theme.textTheme.titleLarge),
                    ),
                    IconButton.filledTonal(
                      tooltip: 'Меньше порций',
                      onPressed: servings > 1
                          ? () => setState(() => _servings = servings - 1)
                          : null,
                      icon: const Icon(Icons.remove),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text('$servings порц.', style: theme.textTheme.titleMedium),
                    ),
                    IconButton.filledTonal(
                      tooltip: 'Больше порций',
                      onPressed: servings < 50
                          ? () => setState(() => _servings = servings + 1)
                          : null,
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                for (final ingredient in recipe.ingredients)
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.circle,
                      size: 8,
                      color: theme.colorScheme.primary,
                    ),
                    minLeadingWidth: 8,
                    title: Text(ingredient.name, style: theme.textTheme.bodyLarge),
                    trailing: Text(
                      ingredient.amountFor(factor),
                      style: theme.textTheme.bodyLarge
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                const SizedBox(height: 24),
                Text('Приготовление', style: theme.textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(
                  'Выполнено шагов: ${_doneSteps.length} из ${recipe.steps.length}',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                for (var i = 0; i < recipe.steps.length; i++)
                  CheckboxListTile(
                    value: _doneSteps.contains(i),
                    onChanged: (_) => _toggleStep(i),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      '${i + 1}. ${recipe.steps[i]}',
                      style: _doneSteps.contains(i)
                          ? TextStyle(
                              decoration: TextDecoration.lineThrough,
                              color: theme.colorScheme.outline,
                            )
                          : null,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 18),
      label: Text(text),
    );
  }
}
