import '../utils/app_images.dart';
import '../utils/text_utils.dart';
import 'ingredient.dart';
import 'recipe_category.dart';

/// Сложность приготовления. Не хранится, а вычисляется по рецепту.
enum Difficulty {
  easy('Легко'),
  medium('Средне'),
  hard('Сложно');

  const Difficulty(this.title);

  final String title;
}

/// Модель рецепта.
class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.emoji,
    required this.cookingMinutes,
    required this.servings,
    required this.ingredients,
    required this.steps,
    this.image,
    this.authorId,
  });

  final String id;
  final String title;
  final String description;
  final RecipeCategory category;
  final String emoji;
  final int cookingMinutes;
  final int servings;
  final List<Ingredient> ingredients;
  final List<String> steps;

  /// Путь к фото в assets (null — стандартная картинка).
  final String? image;

  /// uid пользователя Firebase, который добавил рецепт.
  /// null — встроенный рецепт приложения.
  final String? authorId;

  bool get isBuiltIn => authorId == null;

  String get imageAsset => image ?? AppImages.defaultRecipe;

  bool isOwnedBy(String uid) => authorId == uid;

  /// Геттер: сложность считается из времени и количества шагов.
  Difficulty get difficulty {
    if (cookingMinutes <= 30 && steps.length <= 4) return Difficulty.easy;
    if (cookingMinutes <= 90) return Difficulty.medium;
    return Difficulty.hard;
  }

  String get cookingTimeText => formatMinutes(cookingMinutes);

  /// Подходит ли рецепт под поисковый запрос: ищем в названии и ингредиентах.
  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return title.toLowerCase().contains(q) ||
        ingredients.any((i) => i.name.toLowerCase().contains(q));
  }
}
