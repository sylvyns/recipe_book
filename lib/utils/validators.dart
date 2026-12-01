import 'text_utils.dart';

/// Функция-валидатор для TextFormField: null — всё хорошо, иначе текст ошибки.
typedef Validator = String? Function(String? value);

class Validators {
  Validators._();

  static final RegExp _emailRegExp = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');

  /// Возвращает валидатор, который проверяет, что поле не пустое.
  static Validator notEmpty(String message) =>
      (value) => (value == null || value.trim().isEmpty) ? message : null;

  static String? name(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Введите имя';
    if (v.length < 2) return 'Имя слишком короткое';
    return null;
  }

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Введите email';
    if (!_emailRegExp.hasMatch(v)) return 'Некорректный email';
    return null;
  }

  static String? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Введите пароль';
    if (v.length < 6) return 'Минимум 6 символов';
    if (v.contains(' ')) return 'Пароль не должен содержать пробелы';
    return null;
  }

  /// Замыкание: валидатор «помнит» функцию, которая отдаёт первый пароль.
  static Validator confirmPassword(String Function() original) => (value) {
        if (value == null || value.isEmpty) return 'Повторите пароль';
        if (value != original()) return 'Пароли не совпадают';
        return null;
      };

  static Validator intInRange({
    required int min,
    required int max,
    required String field,
  }) =>
      (value) {
        final n = int.tryParse(value?.trim() ?? '');
        if (n == null) return 'Введите число';
        if (n < min || n > max) return '$field: от $min до $max';
        return null;
      };

  static Validator atLeastOneLine(String message) =>
      (value) => splitLines(value ?? '').isEmpty ? message : null;
}

/// Надёжность пароля от 0 до 4: длина, цифры, заглавные буквы, спецсимволы.
int passwordStrength(String password) {
  if (password.isEmpty) return 0;
  final checks = <bool Function(String)>[
    (p) => p.length >= 8,
    (p) => p.contains(RegExp(r'[0-9]')),
    (p) => p.contains(RegExp(r'[A-ZА-ЯЁ]')),
    (p) => p.contains(RegExp(r'[^A-Za-zА-Яа-яЁё0-9]')),
  ];
  return checks.where((check) => check(password)).length;
}
