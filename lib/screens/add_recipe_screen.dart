import 'package:flutter/material.dart';

import '../data/recipe_repository.dart';
import '../models/ingredient.dart';
import '../models/recipe.dart';
import '../models/recipe_category.dart';
import '../services/auth_service.dart';
import '../utils/text_utils.dart';
import '../utils/ui.dart';
import '../utils/validators.dart';

/// Форма добавления своего рецепта.
class AddRecipeScreen extends StatefulWidget {
  const AddRecipeScreen({super.key});

  @override
  State<AddRecipeScreen> createState() => _AddRecipeScreenState();
}

class _AddRecipeScreenState extends State<AddRecipeScreen> {
  final _repo = RecipeRepository.instance;
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _minutesController = TextEditingController(text: '30');
  final _servingsController = TextEditingController(text: '2');
  final _ingredientsController = TextEditingController();
  final _stepsController = TextEditingController();

  RecipeCategory _category = RecipeCategory.mainCourse;
  bool _saving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _minutesController.dispose();
    _servingsController.dispose();
    _ingredientsController.dispose();
    _stepsController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final recipe = Recipe(
      id: _repo.newId(),
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      category: _category,
      emoji: _category.emoji,
      cookingMinutes: int.parse(_minutesController.text.trim()),
      servings: int.parse(_servingsController.text.trim()),
      // Каждая строка → объект Ingredient (tear-off конструктора).
      ingredients:
          splitLines(_ingredientsController.text).map(Ingredient.parse).toList(),
      steps: splitLines(_stepsController.text).map(stripNumbering).toList(),
      authorId: currentUid,
    );

    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    setState(() => _saving = true);
    await _repo.addRecipe(recipe);
    navigator.pop();
    messenger.showSnackBar(
      SnackBar(content: Text('Рецепт «${recipe.title}» добавлен')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Новый рецепт')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              decoration: fieldDecoration('Название', icon: Icons.restaurant),
              validator: Validators.notEmpty('Введите название'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 2,
              decoration: fieldDecoration('Короткое описание',
                  icon: Icons.notes),
              validator: Validators.notEmpty('Добавьте описание'),
            ),
            const SizedBox(height: 16),
            Text('Категория', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in RecipeCategory.values)
                  ChoiceChip(
                    label: Text('${c.emoji} ${c.title}'),
                    selected: _category == c,
                    onSelected: (_) => setState(() => _category = c),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _minutesController,
                    keyboardType: TextInputType.number,
                    decoration:
                        fieldDecoration('Время, мин', icon: Icons.timer_outlined),
                    validator: Validators.intInRange(
                        min: 1, max: 1440, field: 'Время'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _servingsController,
                    keyboardType: TextInputType.number,
                    decoration: fieldDecoration('Порций',
                        icon: Icons.people_outline),
                    validator: Validators.intInRange(
                        min: 1, max: 50, field: 'Порции'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _ingredientsController,
              minLines: 4,
              maxLines: 10,
              decoration: fieldDecoration(
                'Ингредиенты (каждый с новой строки)',
                hint: 'Мука — 200 г\nЯйца — 2 шт\nСоль — по вкусу',
              ),
              validator: Validators.atLeastOneLine('Добавьте хотя бы один ингредиент'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _stepsController,
              minLines: 4,
              maxLines: 12,
              textCapitalization: TextCapitalization.sentences,
              decoration: fieldDecoration(
                'Шаги приготовления (каждый с новой строки)',
                hint: 'Смешайте муку и яйца\nВыпекайте 30 минут при 180 °C',
              ),
              validator: Validators.atLeastOneLine('Добавьте хотя бы один шаг'),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              icon: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    )
                  : const Icon(Icons.check),
              label: const Text('Сохранить рецепт'),
            ),
          ],
        ),
      ),
    );
  }
}
