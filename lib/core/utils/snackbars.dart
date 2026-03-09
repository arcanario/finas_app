import 'package:flutter/material.dart';

class AppSnackBars {
  AppSnackBars._();

  static void show(
    BuildContext context, {
    required String message,
    IconData icon = Icons.check_circle_outline,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final snackBar = SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: scheme.surfaceContainerHighest,
      content: Row(
        children: [
          Icon(icon, color: scheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    );
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }
}
