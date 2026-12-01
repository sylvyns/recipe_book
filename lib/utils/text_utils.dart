/// 45 → «45 мин», 60 → «1 ч», 90 → «1 ч 30 мин».
String formatMinutes(int minutes) {
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  if (hours == 0) return '$rest мин';
  if (rest == 0) return '$hours ч';
  return '$hours ч $rest мин';
}

/// 05.03.2026
String formatDate(DateTime date) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(date.day)}.${two(date.month)}.${date.year}';
}

/// Делит многострочный текст на непустые строки без лишних пробелов.
List<String> splitLines(String text) => text
    .split('\n')
    .map((line) => line.trim())
    .where((line) => line.isNotEmpty)
    .toList();

/// Убирает нумерацию в начале строки: «1. Нарезать» → «Нарезать».
String stripNumbering(String line) =>
    line.replaceFirst(RegExp(r'^\d+\s*[.)]\s*'), '');
