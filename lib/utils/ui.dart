import 'package:flutter/material.dart';

/// Короткое сообщение внизу экрана.
void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

/// Единый стиль полей ввода.
InputDecoration fieldDecoration(
  String label, {
  IconData? icon,
  String? hint,
  Widget? suffix,
}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    prefixIcon: icon == null ? null : Icon(icon),
    suffixIcon: suffix,
    border: const OutlineInputBorder(),
    alignLabelWithHint: true,
  );
}
