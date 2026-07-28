import 'package:flutter/material.dart';

/// Etiqueta tipo mockup: `HOY · 3 PENDIENTES`
class SectionLabel extends StatelessWidget {
  const SectionLabel({
    super.key,
    required this.left,
    required this.right,
  });

  final String left;
  final String right;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final muted = scheme.onSurface.withValues(alpha: 0.45);
    final secondary = scheme.onSurface.withValues(alpha: 0.65);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 4),
      child: RichText(
        text: TextSpan(
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontSize: 11,
                letterSpacing: 0.8,
              ),
          children: [
            TextSpan(
              text: left.toUpperCase(),
              style: TextStyle(color: muted),
            ),
            TextSpan(
              text: '  ·  ',
              style: TextStyle(color: muted),
            ),
            TextSpan(
              text: right.toUpperCase(),
              style: TextStyle(
                color: secondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
