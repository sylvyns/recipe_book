import 'package:flutter/foundation.dart';

import '../models/recipe.dart';
import '../models/recipe_category.dart';
import 'sample_recipes.dart';

/// Варианты сортировки списка.
enum RecipeSort {
  byTitle('По названию'),
  fastFirst('Сначала быстрые'),
  slowFirst('Сначала долгие');

  const RecipeSort(this.title);

  final String title;
}

typedef RecipeComparator = int Function(Recipe a, Recipe b);

/// Каждой сортировке соответствует функция сравнения (функции как значения).
final Map<RecipeSort, RecipeComparator> _comparators = {
  RecipeSort.byTitle: (a, b) => a.title.compareTo(b.title),
  RecipeSort.fastFirst: (a, b) => a.cookingMinutes.compareTo(b.cookingMinutes),
  RecipeSort.slowFirst: (a, b) => b.cookingMinutes.compareTo(a.cookingMinutes),
};

/// Чистая функция: фильтрует и сортирует рецепты, не меняя исходный список.
List<Recipe> filterRecipes(
  Iterable<Recipe> source, {
  String query = '',
  RecipeCategory? category,
  RecipeSort sort = RecipeSort.byTitle,
}) {
  return source
      .where((r) => category == null || r.category == category)
      .where((r) => r.matches(query))
      .toList()
    ..sort(_comparators[sort]);
}

/// Хранилище рецептов и избранного.
///
/// Один общий объект на всё приложение (синглтон). Когда данные меняются,
/// он вызывает notifyListeners(), и экраны с ListenableBuilder перерисовываются.
class RecipeRepository extends ChangeNotifier {
  RecipeRepository._();

  static final RecipeRepository instance = RecipeRepository._();

  final List<Recipe> _recipes = [];

  /// uid пользователя → множество id избранных рецептов.
  /// У каждого пользователя Firebase своё избранное.
  final Map<String, Set<String>> _favorites = {};

  bool _isLoading = false;
  bool _isLoaded = false;

  bool get isLoading => _isLoading;

  List<Recipe> get recipes => List.unmodifiable(_recipes);

  /// Асинхронная загрузка. Задержка имитирует запрос к серверу.
  Future<void> load({bool force = false}) async {
    if (_isLoading || (_isLoaded && !force)) return;
    _isLoading = true;

    await Future.delayed(const Duration(milliseconds: 600));

    if (!_isLoaded) _recipes.addAll(sampleRecipes);
    _isLoaded = true;
    _isLoading = false;
    notifyListeners();
  }

  Recipe? byId(String id) {
    for (final recipe in _recipes) {
      if (recipe.id == id) return recipe;
    }
    return null;
  }

  List<Recipe> recipesOf(String uid) =>
      _recipes.where((r) => r.isOwnedBy(uid)).toList();

  Future<void> addRecipe(Recipe recipe) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _recipes.insert(0, recipe);
    notifyListeners();
  }

  Future<void> deleteRecipe(String id) async {
    _recipes.removeWhere((r) => r.id == id);
    for (final ids in _favorites.values) {
      ids.remove(id);
    }
    notifyListeners();
  }

  bool isFavorite(String uid, String recipeId) =>
      _favorites[uid]?.contains(recipeId) ?? false;

  void toggleFavorite(String uid, String recipeId) {
    final ids = _favorites.putIfAbsent(uid, () => <String>{});
    // add() возвращает false, если элемент уже был в множестве.
    if (!ids.add(recipeId)) ids.remove(recipeId);
    notifyListeners();
  }

  List<Recipe> favoritesOf(String uid) {
    final ids = _favorites[uid] ?? const <String>{};
    return _recipes.where((r) => ids.contains(r.id)).toList();
  }

  String newId() => 'u${DateTime.now().microsecondsSinceEpoch}';
}
