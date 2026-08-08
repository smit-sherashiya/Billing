import 'package:flutter/material.dart';

import '../tokens/speedy_tokens.dart';

class SpeedyResponsiveContainer extends StatelessWidget {
  const SpeedyResponsiveContainer({
    required this.child,
    super.key,
    this.maxWidth = SpeedyLayout.contentWidth,
    this.padding,
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final gutter = SpeedyLayout.pageGutterFor(constraints.maxWidth);
        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Padding(
              padding: padding ?? EdgeInsets.all(gutter),
              child: child,
            ),
          ),
        );
      },
    );
  }
}

class SpeedyPageHeader extends StatelessWidget {
  const SpeedyPageHeader({
    required this.title,
    super.key,
    this.subtitle,
    this.actions = const [],
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineLarge),
        if (subtitle case final subtitle?) ...[
          const SizedBox(height: SpeedySpacing.xs),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
    if (actions.isEmpty) return heading;
    return LayoutBuilder(
      builder: (context, constraints) {
        final actionGroup = Wrap(
          spacing: SpeedySpacing.xs,
          runSpacing: SpeedySpacing.xs,
          children: actions,
        );
        if (constraints.maxWidth < SpeedyLayout.compactBreakpoint) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              heading,
              const SizedBox(height: SpeedySpacing.md),
              actionGroup,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: heading),
            const SizedBox(width: SpeedySpacing.lg),
            actionGroup,
          ],
        );
      },
    );
  }
}

class SpeedyCard extends StatelessWidget {
  const SpeedyCard({
    required this.child,
    super.key,
    this.padding = const EdgeInsets.all(SpeedySpacing.md),
    this.onTap,
    this.semanticLabel,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final content = Padding(padding: padding, child: child);
    return Semantics(
      container: true,
      button: onTap != null,
      label: semanticLabel,
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: onTap == null ? Clip.none : Clip.antiAlias,
        child: onTap == null
            ? content
            : InkWell(
                onTap: onTap,
                mouseCursor: SystemMouseCursors.click,
                child: content,
              ),
      ),
    );
  }
}

class SurfacePanel extends StatelessWidget {
  const SurfacePanel({
    required this.child,
    super.key,
    this.padding = const EdgeInsets.all(SpeedySpacing.md),
    this.elevated = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(SpeedyRadii.card),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant,
          width: SpeedyBorders.standard,
        ),
        boxShadow: elevated ? SpeedyElevation.floatingShadow : const [],
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

class SpeedySection extends StatelessWidget {
  const SpeedySection({
    required this.title,
    required this.child,
    super.key,
    this.subtitle,
    this.trailing,
    this.padding = const EdgeInsets.all(SpeedySpacing.md),
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return SpeedyCard(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleLarge),
                    if (subtitle case final subtitle?) ...[
                      const SizedBox(height: SpeedySpacing.xxs),
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing case final trailing?) ...[
                const SizedBox(width: SpeedySpacing.md),
                trailing,
              ],
            ],
          ),
          const SizedBox(height: SpeedySpacing.md),
          child,
        ],
      ),
    );
  }
}
