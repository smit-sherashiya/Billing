import 'package:flutter/material.dart';

import '../tokens/speedy_tokens.dart';
import 'speedy_status_chip.dart';

enum SpeedyMasterRecordAction { edit, toggleActive }

class SpeedyMasterRecordColumn {
  const SpeedyMasterRecordColumn({required this.value, required this.width});

  final String? value;
  final double width;
}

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
    this.wideColumns = const [],
    this.wideBreakpoint = 820,
  });

  final String title;
  final List<String> metadata;
  final bool isActive;
  final VoidCallback onView;
  final VoidCallback onEdit;
  final VoidCallback onToggleActive;
  final Key? moreMenuKey;
  final List<SpeedyMasterRecordColumn> wideColumns;
  final double wideBreakpoint;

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
          constraints: const BoxConstraints(minHeight: 60),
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
          child: LayoutBuilder(
            builder: (context, constraints) {
              final useColumns =
                  wideColumns.isNotEmpty &&
                  constraints.maxWidth >= wideBreakpoint;
              return Row(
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
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(fontWeight: SpeedyTypography.semiBold),
                        ),
                        if (!useColumns) ...[
                          const SizedBox(height: SpeedySpacing.xxs),
                          Text(
                            metadata.isEmpty
                                ? 'No additional details'
                                : metadata.join('  \u00b7  '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (useColumns)
                    for (final column in wideColumns) ...[
                      const SizedBox(width: SpeedySpacing.md),
                      SizedBox(
                        width: column.width,
                        child: Text(
                          column.value?.trim().isNotEmpty == true
                              ? column.value!
                              : '\u2014',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: column.value?.trim().isNotEmpty == true
                                    ? null
                                    : SpeedyColors.textDisabled,
                              ),
                        ),
                      ),
                    ],
                  const SizedBox(width: SpeedySpacing.md),
                  SpeedyStatusChip(
                    label: isActive ? 'Active' : 'Inactive',
                    kind: isActive
                        ? SpeedyStatusKind.success
                        : SpeedyStatusKind.neutral,
                  ),
                  const SizedBox(width: SpeedySpacing.xs),
                  IconButton(
                    tooltip: 'Open details',
                    onPressed: onView,
                    icon: const Icon(Icons.open_in_new_outlined, size: 18),
                  ),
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
              );
            },
          ),
        ),
      ),
    ),
  );
}
