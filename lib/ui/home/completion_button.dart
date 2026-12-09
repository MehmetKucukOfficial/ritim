import 'package:flutter/material.dart';

import '../../core/theme.dart';

/// Dokununca renkle dolan ve içinde onay işareti beliren tamamla düğmesi.
class CompletionButton extends StatelessWidget {
  const CompletionButton({
    super.key,
    required this.done,
    required this.color,
    required this.label,
    required this.onPressed,
  });

  final bool done;
  final Color color;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final outline = Theme.of(context).colorScheme.outlineVariant;
    return Semantics(
      button: true,
      checked: done,
      label: '$label bugün tamamlandı',
      child: GestureDetector(
        onTap: onPressed,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: AnimatedScale(
            scale: done ? 1.0 : 0.92,
            duration: const Duration(milliseconds: 350),
            curve: Curves.elasticOut,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done ? color : Colors.transparent,
                border: Border.all(color: done ? color : outline, width: 2),
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                transitionBuilder: (child, animation) =>
                    ScaleTransition(scale: animation, child: child),
                child: done
                    ? Icon(
                        Icons.check_rounded,
                        key: const ValueKey('done'),
                        color: onColor(color),
                      )
                    : const SizedBox.shrink(key: ValueKey('todo')),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
