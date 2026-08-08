import 'package:flutter/material.dart';

import '../../shared/presentation/design_system/design_system.dart';

class PreviewComponentGallery extends StatefulWidget {
  const PreviewComponentGallery({super.key});

  @override
  State<PreviewComponentGallery> createState() =>
      _PreviewComponentGalleryState();
}

class _PreviewComponentGalleryState extends State<PreviewComponentGallery> {
  final _hoveredButtonStates = WidgetStatesController({WidgetState.hovered});
  final _focusedButtonStates = WidgetStatesController({WidgetState.focused});
  final _focusedInputNode = FocusNode(debugLabel: 'gallery-focused-input');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusedInputNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _hoveredButtonStates.dispose();
    _focusedButtonStates.dispose();
    _focusedInputNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        children: [
          SpeedyResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SpeedyPageHeader(
                  title: 'Shared Design-System Foundation',
                  subtitle:
                      'The Stage B2 reference for tokens, interactions, shared '
                      'primitives, and feedback. Production feature layouts '
                      'remain intentionally unchanged.',
                ),
                const SizedBox(height: SpeedySpacing.lg),
                _typographySection(context),
                const SizedBox(height: SpeedySpacing.lg),
                _surfacesSection(),
                const SizedBox(height: SpeedySpacing.lg),
                _buttonsSection(),
                const SizedBox(height: SpeedySpacing.lg),
                _inputsSection(),
                const SizedBox(height: SpeedySpacing.lg),
                const _StatusesSection(),
                const SizedBox(height: SpeedySpacing.lg),
                _feedbackSection(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _typographySection(BuildContext context) => SpeedySection(
    title: 'Typography hierarchy',
    subtitle: 'Inter with restrained desktop roles and line heights.',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Page title · 22 / Bold',
          style: Theme.of(context).textTheme.headlineLarge,
        ),
        const SizedBox(height: SpeedySpacing.sm),
        Text(
          'Section title · 16 / SemiBold',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: SpeedySpacing.sm),
        Text(
          'Body text · 14 / Regular — compact, predictable desktop work.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: SpeedySpacing.xs),
        Text(
          'Helper text · 12 / Regular',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );

  Widget _surfacesSection() => const SpeedySection(
    title: 'Spacing and surfaces',
    subtitle:
        '4 px spacing scale, 8 px surfaces, quiet borders, and floating-only '
        'elevation.',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: SpeedySpacing.md,
          runSpacing: SpeedySpacing.sm,
          children: [
            _SpacingToken(label: '4', width: SpeedySpacing.xxs),
            _SpacingToken(label: '8', width: SpeedySpacing.xs),
            _SpacingToken(label: '12', width: SpeedySpacing.sm),
            _SpacingToken(label: '16', width: SpeedySpacing.md),
            _SpacingToken(label: '24', width: SpeedySpacing.lg),
            _SpacingToken(label: '32', width: SpeedySpacing.xl),
          ],
        ),
        SizedBox(height: SpeedySpacing.md),
        Wrap(
          spacing: SpeedySpacing.md,
          runSpacing: SpeedySpacing.md,
          children: [
            SizedBox(
              width: 280,
              child: SurfacePanel(
                child: _SurfaceLabel(
                  title: 'Standard surface',
                  detail: '1 px border · no shadow',
                ),
              ),
            ),
            SizedBox(
              width: 280,
              child: SurfacePanel(
                elevated: true,
                child: _SurfaceLabel(
                  title: 'Floating surface',
                  detail: 'Dialogs and popovers only',
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _buttonsSection() => SpeedySection(
    title: 'Buttons and interaction states',
    subtitle:
        'Primary, secondary, quiet, and destructive roles with restrained '
        'desktop state transitions.',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: SpeedySpacing.sm,
          runSpacing: SpeedySpacing.sm,
          children: [
            SpeedyButton.primary(
              label: 'Primary',
              icon: Icons.add,
              onPressed: () {},
            ),
            SpeedyButton.secondary(
              label: 'Secondary',
              icon: Icons.tune,
              onPressed: () {},
            ),
            SpeedyButton.quiet(
              label: 'Quiet',
              icon: Icons.more_horiz,
              onPressed: () {},
            ),
            SpeedyButton.destructive(
              label: 'Destructive',
              icon: Icons.block_outlined,
              onPressed: () {},
            ),
          ],
        ),
        const SizedBox(height: SpeedySpacing.md),
        Wrap(
          spacing: SpeedySpacing.md,
          runSpacing: SpeedySpacing.md,
          children: [
            _GalleryCell(
              title: 'Normal',
              child: SpeedyButton.primary(label: 'Ready', onPressed: () {}),
            ),
            _GalleryCell(
              title: 'Hover',
              child: SpeedyButton.primary(
                label: 'Pointer over',
                statesController: _hoveredButtonStates,
                onPressed: () {},
              ),
            ),
            _GalleryCell(
              title: 'Focus',
              child: SpeedyButton.secondary(
                key: const Key('gallery-focused-button'),
                label: 'Keyboard focus',
                statesController: _focusedButtonStates,
                onPressed: () {},
              ),
            ),
            const _GalleryCell(
              title: 'Disabled',
              child: SpeedyButton.primary(
                label: 'Unavailable',
                onPressed: null,
              ),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _inputsSection() => SpeedySection(
    title: 'Input states',
    subtitle:
        'Compact controls with visible focus, readable disabled content, and '
        'inline validation.',
    child: Wrap(
      spacing: SpeedySpacing.md,
      runSpacing: SpeedySpacing.md,
      children: [
        const _InputCell(
          title: 'Input normal',
          child: SpeedySearchField(
            hintText: 'Search parties',
            semanticLabel: 'Normal search field',
          ),
        ),
        _InputCell(
          title: 'Input focus',
          child: SpeedySearchField(
            key: const Key('gallery-focused-input'),
            focusNode: _focusedInputNode,
            hintText: 'Focused search',
            semanticLabel: 'Focused search field',
          ),
        ),
        const _InputCell(
          title: 'Input error',
          child: SpeedySearchField(
            hintText: 'Search documents',
            semanticLabel: 'Search field with validation error',
            errorText: 'Enter at least two characters.',
          ),
        ),
        const _InputCell(
          title: 'Input disabled',
          child: SpeedySearchField(
            hintText: 'Search unavailable',
            semanticLabel: 'Disabled search field',
            enabled: false,
          ),
        ),
      ],
    ),
  );

  Widget _feedbackSection() => SpeedySection(
    title: 'Feedback and system states',
    subtitle:
        'Explicit loading, empty, validation, success, error, and PDF recovery '
        'states.',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _FeedbackSample(
          title: 'Loading',
          child: SpeedyLoadingState(message: 'Loading records…'),
        ),
        const SizedBox(height: SpeedySpacing.md),
        const _FeedbackSample(
          title: 'Empty',
          child: SpeedyEmptyState(
            title: 'No matching records',
            message: 'Adjust the search or clear the active filters.',
          ),
        ),
        const SizedBox(height: SpeedySpacing.md),
        const _FeedbackSample(
          title: 'Validation / error',
          child: SpeedyInlineFeedback(
            title: 'Check the highlighted fields',
            message: 'Party name is required before this record can be saved.',
            tone: SpeedyFeedbackTone.error,
          ),
        ),
        const SizedBox(height: SpeedySpacing.md),
        const _FeedbackSample(
          title: 'Success',
          child: SpeedyInlineFeedback(
            title: 'Challan #42 saved',
            message: 'The current PDF is ready to print.',
            tone: SpeedyFeedbackTone.success,
          ),
        ),
        const SizedBox(height: SpeedySpacing.md),
        _FeedbackSample(
          title: 'PDF failed / unavailable',
          child: SpeedyInlineFeedback(
            title: 'PDF Failed',
            message:
                'Business data is safe. Printing remains disabled until the '
                'current PDF is generated.',
            tone: SpeedyFeedbackTone.error,
            actionLabel: 'Retry PDF',
            onAction: () {},
          ),
        ),
      ],
    ),
  );
}

class _StatusesSection extends SpeedySection {
  const _StatusesSection()
    : super(
        title: 'Semantic status chips',
        subtitle:
            'Status colors are reserved for meaning and always include text '
            'and an icon.',
        child: const Wrap(
          spacing: SpeedySpacing.xs,
          runSpacing: SpeedySpacing.xs,
          children: [
            SpeedyStatusChip(label: 'Saved', kind: SpeedyStatusKind.success),
            SpeedyStatusChip(
              label: 'PDF Pending',
              kind: SpeedyStatusKind.warning,
            ),
            SpeedyStatusChip(label: 'PDF Failed', kind: SpeedyStatusKind.error),
            SpeedyStatusChip(
              label: 'Bill Pending',
              kind: SpeedyStatusKind.info,
            ),
            SpeedyStatusChip(label: 'Inactive', kind: SpeedyStatusKind.neutral),
          ],
        ),
      );
}

class _SpacingToken extends StatelessWidget {
  const _SpacingToken({required this.label, required this.width});

  final String label;
  final double width;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 72,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label px', style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: SpeedySpacing.xxs),
        Container(
          width: width,
          height: SpeedySpacing.xs,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary,
            borderRadius: BorderRadius.circular(SpeedyRadii.chip),
          ),
        ),
      ],
    ),
  );
}

class _SurfaceLabel extends StatelessWidget {
  const _SurfaceLabel({required this.title, required this.detail});

  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: SpeedySpacing.xxs),
      Text(detail, style: Theme.of(context).textTheme.bodySmall),
    ],
  );
}

class _GalleryCell extends StatelessWidget {
  const _GalleryCell({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 190,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: SpeedySpacing.xs),
        child,
      ],
    ),
  );
}

class _InputCell extends StatelessWidget {
  const _InputCell({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 280,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: SpeedySpacing.xs),
        child,
      ],
    ),
  );
}

class _FeedbackSample extends StatelessWidget {
  const _FeedbackSample({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: Theme.of(context).textTheme.labelMedium),
      const SizedBox(height: SpeedySpacing.xs),
      child,
    ],
  );
}
