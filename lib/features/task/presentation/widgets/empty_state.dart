import 'package:flutter/material.dart';

import '../../../../core/widgets/glass_container.dart';

/// Friendly empty-state prompt in the glass/RTL visual language (FR-021).
///
/// Deliberately has NO add button of its own: the single add entry is the
/// green '+' action (FAB) on the Today tab, so we never show two controls
/// with the same function on one screen.
class EmptyState extends StatelessWidget {
  final String message;

  const EmptyState({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GlassContainer(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(Icons.inbox, size: 48, color: Colors.white70),
            const SizedBox(height: 12),
            Text(message, style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
      ),
    );
  }
}
