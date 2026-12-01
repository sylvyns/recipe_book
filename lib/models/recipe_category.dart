/// Категории рецептов.
///
/// Это «улучшенный» enum из Dart 3: у каждого значения есть свои поля
/// (название и эмодзи), как у объекта класса.
enum RecipeCategory {
  breakfast('Завтраки', '🍳'),
  soup('Супы', '🍲'),
  mainCourse('Основные блюда', '🍛'),
  salad('Салаты', '🥗'),
  bakery('Выпечка и десерты', '🥧'),
  drink('Напитки', '🍹');

  const RecipeCategory(this.title, this.emoji);

  final String title;
  final String emoji;
}
