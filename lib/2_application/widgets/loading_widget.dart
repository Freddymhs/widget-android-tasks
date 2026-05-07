import 'package:flutter/material.dart';

/// ============================================================
/// LOADING WIDGET - Widget reutilizable de carga
/// ============================================================

class LoadingWidget extends StatelessWidget {
  final String? message;
  final bool fullScreen;
  final Color? color;

  const LoadingWidget({
    super.key,
    this.message,
    this.fullScreen = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final widget = Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: color ?? Theme.of(context).colorScheme.primary,
          ),
          if (message != null) ...[
            const SizedBox(height: 16),
            Text(
              message!,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );

    if (fullScreen) {
      return Scaffold(body: widget);
    }

    return widget;
  }
}
