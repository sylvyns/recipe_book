import 'package:flutter/material.dart';

import '../data/recipe_repository.dart';
import '../models/recipe_category.dart';
import '../widgets/empty_state.dart';
import '../widgets/recipe_card.dart';
import 'add_recipe_screen.dart';

/// Вкладка «Рецепты»: поиск, фильтр по категориям, сортировка.
class RecipesTab extends StatefulWidget {
  const RecipesTab({super.key});

  @override
  State<RecipesTab> createState() => _RecipesTabState();
}

class _RecipesTabState extends State<RecipesTab> {
  final _repo = RecipeRepository.instance;
  final _searchController = TextEditingController();

  String _query = '';
  RecipeCategory? _category; // null — все категории
  RecipeSort _sort = RecipeSort.byTitle;

  @override
  void initState() {
    super.initState();
    _repo.load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openAddRecipe() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AddRecipeScreen()),
    );
  }

  Widget _categoryChip(String label, RecipeCategory? category) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        label: Text(label),
        selected: _category == category,
        onSelected: (_) => setState(() => _category = category),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Книга рецептов'),
        actions: [
          PopupMenuButton<RecipeSort>(
            icon: const Icon(Icons.sort),
            tooltip: 'Сортировка',
            initialValue: _sort,
            onSelected: (sort) => setState(() => _sort = sort),
            itemBuilder: (_) => [
              for (final sort in RecipeSort.values)
                PopupMenuItem(value: sort, child: Text(sort.title)),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddRecipe,
        icon: const Icon(Icons.add),
        label: const Text('Рецепт'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Поиск по названию или ингредиенту',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Очистить',
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      ),
                border: const OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                _categoryChip('Все', null),
                for (final c in RecipeCategory.values)
                  _categoryChip('${c.emoji} ${c.title}', c),
              ],
            ),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: _repo,
              builder: (context, _) {
                if (_repo.isLoading && _repo.recipes.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                final list = filterRecipes(
                  _repo.recipes,
                  query: _query,
                  category: _category,
                  sort: _sort,
                );
                if (list.isEmpty) {
                  return const EmptyState(
                    emoji: '🔍',
                    title: 'Ничего не найдено',
                    subtitle: 'Измените запрос или выберите другую категорию',
                  );
                }
                return RefreshIndicator(
                  onRefresh: () => _repo.load(force: true),
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 96),
                    itemCount: list.length,
                    itemBuilder: (_, i) => RecipeCard(recipe: list[i]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
