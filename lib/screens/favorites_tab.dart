import 'package:flutter/material.dart';

import '../data/recipe_repository.dart';
import '../services/auth_service.dart';
import '../widgets/empty_state.dart';
import '../widgets/recipe_card.dart';

/// Вкладка «Избранное» — у каждого пользователя своё.
class FavoritesTab extends StatelessWidget {
  const FavoritesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = RecipeRepository.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('Избранное')),
      body: ListenableBuilder(
        listenable: repo,
        builder: (context, _) {
          final favorites = repo.favoritesOf(currentUid);
          if (favorites.isEmpty) {
            return const EmptyState(
              emoji: '🤍',
              title: 'Пока пусто',
              subtitle: 'Нажмите на сердечко у рецепта, чтобы сохранить его здесь',
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
            itemCount: favorites.length,
            itemBuilder: (_, i) => RecipeCard(recipe: favorites[i]),
          );
        },
      ),
    );
  }
}
