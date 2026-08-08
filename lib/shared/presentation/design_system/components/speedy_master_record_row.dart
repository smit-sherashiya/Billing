import 'package:flutter/material.dart';

import '../tokens/speedy_tokens.dart';
import 'speedy_status_chip.dart';

enum SpeedyMasterRecordAction { edit, toggleActive }

class SpeedyMasterRecordRow extends StatelessWidget {
  const SpeedyMasterRecordRow({
    required this.title,
    required this.metadata,
    required this.isActive,
    required this.onView,
    required this.onEdit,
    required this.onToggleActive,
    super.key,
    this.moreMenuKey,
  });

  final String title;
  final List<String> metadata;
  final bool isActive;
  final VoidCallback onView;
  final VoidCallback onEdit;
  final VoidCallback onToggleActive;
  final Key? moreMenuKey;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'View $title details',
    child: Material(
      color: Theme.of(context).colorScheme.surface,
      child: InkWell(
        onTap: onView,
        mouseCursor: SystemMouseCursors.click,
        hoverColor: Theme.of(
          context,
        ).colorScheme.primaryContainer.withValues(alpha: 0.24),
        focusColor: Theme.of(
          context,
        ).colorScheme.primaryContainer.withValues(alpha: 0.4),
        child: Container(
          constraints: const BoxConstraints(minHeight: 68),
          padding: const EdgeInsets.symmetric(
            horizontal: SpeedySpacing.md,
            vertical: SpeedySpacing.xs,
          ),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: SpeedyTypography.semiBold,
                      ),
                    ),
                    const SizedBox(height: SpeedySpacing.xxs),
                    Text(
                      metadata.isEmpty
                          ? 'No additional details'
                          : metadata.join('  ·  '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: SpeedySpacing.md),
              SpeedyStatusChip(
                label: isActive ? 'Active' : 'Inactive',
                kind: isActive
                    ? SpeedyStatusKind.success
                    : SpeedyStatusKind.neutral,
              ),
              const SizedBox(width: SpeedySpacing.xs),
              TextButton(onPressed: onView, child: const Text('View')),
              PopupMenuButton<SpeedyMasterRecordAction>(
                key: moreMenuKey,
                tooltip: 'More actions',
                onSelected: (action) => switch (action) {
                  SpeedyMasterRecordAction.edit => onEdit(),
                  SpeedyMasterRecordAction.toggleActive => onToggleActive(),
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: SpeedyMasterRecordAction.edit,
                    child: ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.edit_outlined, size: 18),
                      title: Text('Edit'),
                    ),
                  ),
                  PopupMenuItem(
                    value: SpeedyMasterRecordAction.toggleActive,
                    child: ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        isActive
                            ? Icons.pause_circle_outline
                            : Icons.play_circle_outline,
                        size: 18,
                      ),
                      title: Text(isActive ? 'Deactivate' : 'Activate'),
                    ),
                  ),
                ],
                icon: const Icon(Icons.more_horiz),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
