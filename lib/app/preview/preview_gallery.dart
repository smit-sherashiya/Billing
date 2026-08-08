import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class PreviewDestination {
  const PreviewDestination({
    required this.title,
    required this.subtitle,
    required this.path,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final String path;
  final IconData icon;
}

const previewDestinations = [
  PreviewDestination(
    title: 'Desktop shell',
    subtitle: 'Current protected application shell with safe sample identity.',
    path: '/shell',
    icon: Icons.desktop_windows_outlined,
  ),
  PreviewDestination(
    title: 'Yearly Transactions',
    subtitle: 'Billed, bill-pending, and cancelled sample transactions.',
    path: '/transactions',
    icon: Icons.receipt_long_outlined,
  ),
  PreviewDestination(
    title: 'Party Master',
    subtitle: 'Active and inactive parties backed by in-memory data.',
    path: '/parties',
    icon: Icons.groups_outlined,
  ),
  PreviewDestination(
    title: 'Broker Master',
    subtitle: 'Representative broker list and details navigation.',
    path: '/brokers',
    icon: Icons.handshake_outlined,
  ),
  PreviewDestination(
    title: 'Challan editor',
    subtitle: 'Saved Challan edit state with sample Taka rows.',
    path: '/challans/1/edit',
    icon: Icons.edit_document,
  ),
  PreviewDestination(
    title: 'Challan details',
    subtitle: 'Protected details and revision state without login.',
    path: '/challans/1',
    icon: Icons.description_outlined,
  ),
  PreviewDestination(
    title: 'Bill editor',
    subtitle: 'Finalised Bill edit state with calculated sample totals.',
    path: '/bills/1/edit',
    icon: Icons.request_quote_outlined,
  ),
  PreviewDestination(
    title: 'Bill details',
    subtitle: 'Protected Bill details and revision state.',
    path: '/bills/1',
    icon: Icons.article_outlined,
  ),
  PreviewDestination(
    title: 'Business Profile',
    subtitle: 'Real production screen over a safe in-memory profile.',
    path: '/settings/business-profile',
    icon: Icons.business_outlined,
  ),
  PreviewDestination(
    title: 'User Profile',
    subtitle: 'Representative operator details without authentication.',
    path: '/profile',
    icon: Icons.account_circle_outlined,
  ),
  PreviewDestination(
    title: 'Quality Master',
    subtitle: 'In-memory quality records and validation workflow.',
    path: '/settings/qualities',
    icon: Icons.category_outlined,
  ),
  PreviewDestination(
    title: 'Settings / System Status',
    subtitle: 'Safe settings view; restore is intentionally unavailable.',
    path: '/settings',
    icon: Icons.settings_outlined,
  ),
  PreviewDestination(
    title: 'History',
    subtitle: 'Representative current and cancelled document history.',
    path: '/history',
    icon: Icons.history,
  ),
  PreviewDestination(
    title: 'Component Gallery',
    subtitle:
        'Normal, interactive, disabled, loading, empty, and error states.',
    path: '/components',
    icon: Icons.widgets_outlined,
  ),
];

class PreviewHome extends StatelessWidget {
  const PreviewHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SpeedyBill UI Preview'),
        actions: const [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Center(child: Chip(label: Text('DEBUG ONLY'))),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                'Preview Home / Component Gallery',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'All destinations use preview-only in-memory providers. '
                'No production database, licence server, backup, restore, or '
                'startup gate is constructed.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 360,
                  mainAxisExtent: 152,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemCount: previewDestinations.length,
                itemBuilder: (context, index) {
                  final item = previewDestinations[index];
                  return Card(
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      key: Key('preview-destination-${item.path}'),
                      onTap: () => context.go(item.path),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(item.icon),
                            const SizedBox(height: 12),
                            Text(
                              item.title,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 6),
                            Expanded(
                              child: Text(
                                item.subtitle,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PreviewRouteFrame extends StatelessWidget {
  const PreviewRouteFrame({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Material(
          color: Theme.of(context).colorScheme.inverseSurface,
          child: SafeArea(
            bottom: false,
            child: SizedBox(
              height: 36,
              child: Row(
                children: [
                  const SizedBox(width: 8),
                  TextButton.icon(
                    key: const Key('preview-home-action'),
                    onPressed: () => context.go('/preview'),
                    style: TextButton.styleFrom(
                      foregroundColor: Theme.of(
                        context,
                      ).colorScheme.onInverseSurface,
                    ),
                    icon: const Icon(Icons.arrow_back, size: 18),
                    label: const Text('Preview Home'),
                  ),
                  const Spacer(),
                  Text(
                    'DEBUG PREVIEW · IN-MEMORY DATA',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onInverseSurface,
                    ),
                  ),
                  const SizedBox(width: 16),
                ],
              ),
            ),
          ),
        ),
        Expanded(child: child),
      ],
    );
  }
}

class PreviewComponentGallery extends StatelessWidget {
  const PreviewComponentGallery({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'Shared Component States',
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: 8),
          const Text(
            'These controls expose interaction and feedback states for future '
            'redesign work; production feature screens are not restyled here.',
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              _StateCard(
                title: 'Normal',
                child: FilledButton(
                  onPressed: () {},
                  child: const Text('Primary action'),
                ),
              ),
              _StateCard(
                title: 'Hover / focus',
                child: OutlinedButton(
                  autofocus: true,
                  onPressed: () {},
                  child: const Text('Use pointer or Tab'),
                ),
              ),
              const _StateCard(
                title: 'Disabled',
                child: FilledButton(
                  onPressed: null,
                  child: Text('Unavailable'),
                ),
              ),
              const _StateCard(
                title: 'Loading',
                width: 320,
                child: Row(
                  children: [
                    SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    SizedBox(width: 12),
                    Expanded(child: Text('Loading records…')),
                  ],
                ),
              ),
              const _StateCard(
                title: 'Empty',
                child: Text('No matching records. Adjust the filters.'),
              ),
              const _StateCard(
                title: 'Validation error',
                width: 320,
                child: TextField(
                  decoration: InputDecoration(
                    labelText: 'Party name',
                    errorText: 'Party name is required.',
                  ),
                ),
              ),
              _StateCard(
                title: 'PDF failed / unavailable',
                width: 320,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PDF Failed',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text('Business data is safe. Printing is disabled.'),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () {},
                      child: const Text('Retry PDF'),
                    ),
                  ],
                ),
              ),
              _StateCard(
                title: 'Saved success',
                child: FilledButton.icon(
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Challan #42 saved')),
                  ),
                  icon: const Icon(Icons.check),
                  label: const Text('Show success'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StateCard extends StatelessWidget {
  const _StateCard({
    required this.title,
    required this.child,
    this.width = 260,
  });

  final String title;
  final Widget child;
  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 16),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class PreviewUnavailableScreen extends StatelessWidget {
  const PreviewUnavailableScreen({
    required this.title,
    required this.reason,
    super.key,
  });

  final String title;
  final String reason;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.block_outlined, size: 40),
                  const SizedBox(height: 16),
                  Text(title, style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  Text(reason, textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
