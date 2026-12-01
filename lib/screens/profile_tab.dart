import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../data/recipe_repository.dart';
import '../services/auth_service.dart';
import '../utils/app_images.dart';
import '../utils/text_utils.dart';
import '../utils/ui.dart';
import '../widgets/recipe_card.dart';

/// Вкладка «Профиль»: данные из Firebase, статистика, свои рецепты, выход.
class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  Future<void> _resetPassword(BuildContext context, String? email) async {
    if (email == null) return;
    try {
      await AuthService.instance.sendPasswordReset(email);
      if (context.mounted) {
        showMessage(context, 'Письмо для смены пароля отправлено на $email');
      }
    } on AuthException catch (e) {
      if (context.mounted) showMessage(context, e.message);
    }
  }

  Future<void> _signOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Выйти из аккаунта?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Выйти'),
          ),
        ],
      ),
    );
    if (confirmed == true) await AuthService.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Профиль')),
      body: StreamBuilder<User?>(
        stream: AuthService.instance.userChanges,
        initialData: AuthService.instance.currentUser,
        builder: (context, snapshot) {
          final user = snapshot.data;
          if (user == null) return const SizedBox.shrink();
          return _buildProfile(context, user);
        },
      ),
    );
  }

  Widget _buildProfile(BuildContext context, User user) {
    final theme = Theme.of(context);
    final displayName = user.displayName?.trim() ?? '';
    final name = displayName.isEmpty ? 'Без имени' : displayName;
    final created = user.metadata.creationTime;
    final repo = RecipeRepository.instance;

    return ListenableBuilder(
      listenable: repo,
      builder: (context, _) {
        final myRecipes = repo.recipesOf(user.uid);
        final favoritesCount = repo.favoritesOf(user.uid).length;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Фото-шапка, на которую «наезжает» аватар.
            SizedBox(
              height: 210,
              child: Stack(
                children: [
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: 160,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: Image.asset(
                        AppImages.header,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            ColoredBox(color: theme.colorScheme.primaryContainer),
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: CircleAvatar(
                      radius: 52,
                      backgroundColor: theme.colorScheme.surface,
                      child: CircleAvatar(
                        radius: 47,
                        child: Text(
                          name.substring(0, 1).toUpperCase(),
                          style: const TextStyle(fontSize: 38),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              name,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
            Text(
              user.email ?? '',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            if (created != null)
              Text(
                'С нами с ${formatDate(created)}',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
            const SizedBox(height: 20),
            Row(
              children: [
                _StatCard(title: 'Мои рецепты', value: myRecipes.length),
                const SizedBox(width: 12),
                _StatCard(title: 'В избранном', value: favoritesCount),
              ],
            ),
            const SizedBox(height: 20),
            if (myRecipes.isNotEmpty) ...[
              Text('Мои рецепты', style: theme.textTheme.titleLarge),
              const SizedBox(height: 4),
              for (final recipe in myRecipes) RecipeCard(recipe: recipe),
              const SizedBox(height: 12),
            ],
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.lock_reset),
                    title: const Text('Сменить пароль'),
                    subtitle: const Text('Пришлём ссылку на почту'),
                    onTap: () => _resetPassword(context, user.email),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(Icons.logout, color: theme.colorScheme.error),
                    title: Text(
                      'Выйти',
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                    onTap: () => _signOut(context),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.title, required this.value});

  final String title;
  final int value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Text(
                '$value',
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(title, style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}
