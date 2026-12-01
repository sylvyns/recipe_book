import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_book/data/recipe_repository.dart';
import 'package:recipe_book/data/sample_recipes.dart';
import 'package:recipe_book/models/ingredient.dart';
import 'package:recipe_book/models/recipe_category.dart';
import 'package:recipe_book/utils/text_utils.dart';
import 'package:recipe_book/utils/validators.dart';

void main() {
  group('Ingredient.parse', () {
    test('название, число и единица', () {
      final i = Ingredient.parse('Мука — 200 г');
      expect(i.name, 'Мука');
      expect(i.quantity, 200);
      expect(i.unit, 'г');
    });

    test('дробное число с запятой и обычный дефис', () {
      final i = Ingredient.parse('Перец - 0,5 шт');
      expect(i.name, 'Перец');
      expect(i.quantity, 0.5);
      expect(i.unit, 'шт');
    });

    test('«по вкусу» без числа', () {
      final i = Ingredient.parse('Соль — по вкусу');
      expect(i.quantity, isNull);
      expect(i.amountFor(2), 'по вкусу');
    });

    test('строка без тире — только название', () {
      final i = Ingredient.parse('Зелень');
      expect(i.name, 'Зелень');
      expect(i.amountFor(1), '');
    });
  });

  test('пересчёт количества на порции', () {
    const eggs = Ingredient('Яйца', quantity: 3, unit: 'шт');
    expect(eggs.amountFor(2), '6 шт');
    expect(eggs.amountFor(0.5), '1,5 шт');
  });

  test('formatMinutes', () {
    expect(formatMinutes(45), '45 мин');
    expect(formatMinutes(60), '1 ч');
    expect(formatMinutes(90), '1 ч 30 мин');
  });

  test('stripNumbering', () {
    expect(stripNumbering('1. Нарезать лук'), 'Нарезать лук');
    expect(stripNumbering('2) Обжарить'), 'Обжарить');
  });

  group('filterRecipes', () {
    test('поиск по ингредиенту', () {
      final result = filterRecipes(sampleRecipes, query: 'творог');
      expect(result.map((r) => r.title), ['Сырники']);
    });

    test('фильтр по категории', () {
      final result =
          filterRecipes(sampleRecipes, category: RecipeCategory.soup);
      expect(result.length, 2);
    });

    test('сортировка: сначала быстрые', () {
      final result = filterRecipes(sampleRecipes, sort: RecipeSort.fastFirst);
      expect(result.first.cookingMinutes, 15);
      expect(result.last.title, 'Бешбармак');
    });
  });

  group('Validators', () {
    test('email', () {
      expect(Validators.email('user@mail.kz'), isNull);
      expect(Validators.email('user@'), isNotNull);
      expect(Validators.email(''), isNotNull);
    });

    test('пароль и подтверждение', () {
      expect(Validators.password('12345'), isNotNull);
      expect(Validators.password('qwerty1'), isNull);
      final confirm = Validators.confirmPassword(() => 'qwerty1');
      expect(confirm('qwerty1'), isNull);
      expect(confirm('qwerty2'), 'Пароли не совпадают');
    });

    test('надёжность пароля', () {
      expect(passwordStrength(''), 0);
      expect(passwordStrength('abc'), 0);
      expect(passwordStrength('Abc12345!'), 4);
    });
  });
}
