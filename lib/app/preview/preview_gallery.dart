import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../shared/presentation/design_system/design_system.dart';

export 'preview_component_gallery.dart';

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
    title: 'Transactions · Empty',
    subtitle: 'No-record feedback and the approved New Challan entry point.',
    path: '/transactions-empty',
    icon: Icons.inbox_outlined,
  ),
  PreviewDestination(
    title: 'Transactions · No results',
    subtitle: 'A populated FY with a search that has no matching records.',
    path: '/transactions-no-results',
    icon: Icons.search_off_outlined,
  ),
  PreviewDestination(
    title: 'Sales Register · Idle',
    subtitle: 'Ready state for the currently selected viewing FY.',
    path: '/transactions-export-idle',
    icon: Icons.download_outlined,
  ),
  PreviewDestination(
    title: 'Sales Register · Generating',
    subtitle: 'Click Export to inspect the restrained generating state.',
    path: '/transactions-export-generating',
    icon: Icons.sync_outlined,
  ),
  PreviewDestination(
    title: 'Sales Register · Success',
    subtitle: 'Click Export to inspect Open File and Open Folder actions.',
    path: '/transactions-export-success',
    icon: Icons.check_circle_outline,
  ),
  PreviewDestination(
    title: 'Sales Register · Blocked',
    subtitle: 'Click Export to inspect fixed-GST validation feedback.',
    path: '/transactions-export-blocked',
    icon: Icons.block_outlined,
  ),
  PreviewDestination(
    title: 'Sales Register · Failed',
    subtitle: 'Click Export to inspect persistent failure feedback.',
    path: '/transactions-export-error',
    icon: Icons.error_outline,
  ),
  PreviewDestination(
    title: 'Party Master',
    subtitle: 'Active and inactive parties backed by in-memory data.',
    path: '/parties',
    icon: Icons.groups_outlined,
  ),
  PreviewDestination(
    title: 'Party · Empty',
    subtitle: 'Party Master empty state and Add Party action.',
    path: '/parties-empty',
    icon: Icons.group_off_outlined,
  ),
  PreviewDestination(
    title: 'Party · No results',
    subtitle: 'Filtered Party feedback and clear-search action.',
    path: '/parties-no-results',
    icon: Icons.search_off_outlined,
  ),
  PreviewDestination(
    title: 'Party details',
    subtitle: 'Grouped identity, addresses, tax, contact, and Challans.',
    path: '/parties/1',
    icon: Icons.person_outline,
  ),
  PreviewDestination(
    title: 'Add Party',
    subtitle: 'Grouped desktop Party form with inline validation.',
    path: '/parties/new',
    icon: Icons.person_add_outlined,
  ),
  PreviewDestination(
    title: 'Edit Party',
    subtitle: 'Populated Party form and existing unsaved-change behavior.',
    path: '/parties/1/edit',
    icon: Icons.manage_accounts_outlined,
  ),
  PreviewDestination(
    title: 'Broker Master',
    subtitle: 'Representative broker list and details navigation.',
    path: '/brokers',
    icon: Icons.handshake_outlined,
  ),
  PreviewDestination(
    title: 'Broker · Empty',
    subtitle: 'Broker Master empty state and Add Broker action.',
    path: '/brokers-empty',
    icon: Icons.person_off_outlined,
  ),
  PreviewDestination(
    title: 'Broker · No results',
    subtitle: 'Filtered Broker feedback and clear-search action.',
    path: '/brokers-no-results',
    icon: Icons.search_off_outlined,
  ),
  PreviewDestination(
    title: 'Broker details',
    subtitle: 'Grouped Broker identity, contact, address, and status.',
    path: '/brokers/1',
    icon: Icons.contact_page_outlined,
  ),
  PreviewDestination(
    title: 'Add Broker',
    subtitle: 'Grouped Broker form with optional mobile preserved.',
    path: '/brokers/new',
    icon: Icons.person_add_alt_outlined,
  ),
  PreviewDestination(
    title: 'Edit Broker',
    subtitle: 'Populated Broker form and existing validation behavior.',
    path: '/brokers/1/edit',
    icon: Icons.edit_note_outlined,
  ),
  PreviewDestination(
    title: 'Challan editor \u00b7 8 rows',
    subtitle: 'Saved Challan edit state with a normal Taka workload.',
    path: '/challans/1/edit',
    icon: Icons.edit_document,
  ),
  PreviewDestination(
    title: 'New Challan \u00b7 1 row',
    subtitle: 'Editable new-document state and keyboard-first first row.',
    path: '/parties/1/challans/new',
    icon: Icons.note_add_outlined,
  ),
  PreviewDestination(
    title: 'Challan editor \u00b7 48 rows',
    subtitle: 'Maximum supported Taka workload and scrolling behavior.',
    path: '/challans/5/edit',
    icon: Icons.table_rows_outlined,
  ),
  PreviewDestination(
    title: 'Challan details \u00b7 PDF available',
    subtitle: 'Saved document hierarchy, actions, Taka table, and timeline.',
    path: '/challans/1',
    icon: Icons.description_outlined,
  ),
  PreviewDestination(
    title: 'Challan details \u00b7 PDF unavailable',
    subtitle: 'Current-revision warning with Print and Bill actions gated.',
    path: '/challans/2',
    icon: Icons.picture_as_pdf_outlined,
  ),
  PreviewDestination(
    title: 'Challan \u00b7 narrow desktop',
    subtitle: 'Open the 48-row editor and resize Preview to a narrow width.',
    path: '/challans/5/edit',
    icon: Icons.width_normal_outlined,
  ),
  PreviewDestination(
    title: 'Bill editor · finalised',
    subtitle: 'Calculated totals and a Bill-specific Remark.',
    path: '/bills/1/edit',
    icon: Icons.request_quote_outlined,
  ),
  PreviewDestination(
    title: 'Bill editor · draft',
    subtitle: 'Initial Bill state with an empty independent Remark.',
    path: '/bills/2/edit',
    icon: Icons.edit_note_outlined,
  ),
  PreviewDestination(
    title: 'Bill details · PDF available',
    subtitle: 'Finalised document hierarchy, calculations, and timeline.',
    path: '/bills/1',
    icon: Icons.article_outlined,
  ),
  PreviewDestination(
    title: 'Bill details · cancelled',
    subtitle: 'Linked cancellation status and reason presentation.',
    path: '/bills/3',
    icon: Icons.cancel_outlined,
  ),
  PreviewDestination(
    title: 'Bill details · PDF unavailable',
    subtitle: 'Current-revision Print gating and Retry PDF action.',
    path: '/bills/4',
    icon: Icons.picture_as_pdf_outlined,
  ),
  PreviewDestination(
    title: 'Bill · narrow desktop',
    subtitle: 'Open the draft editor and resize Preview to a narrow width.',
    path: '/bills/2/edit',
    icon: Icons.width_normal_outlined,
  ),
  PreviewDestination(
    title: 'Business Profile',
    subtitle: 'Real production screen over a safe in-memory profile.',
    path: '/settings/business-profile',
    icon: Icons.business_outlined,
  ),
  PreviewDestination(
    title: 'Edit Business Profile',
    subtitle: 'Grouped editing and document-header layout previews.',
    path: '/settings/business-profile/edit',
    icon: Icons.edit_note_outlined,
  ),
  PreviewDestination(
    title: 'User Profile',
    subtitle: 'Representative operator details without authentication.',
    path: '/profile',
    icon: Icons.account_circle_outlined,
  ),
  PreviewDestination(
    title: 'Edit User Profile',
    subtitle: 'Editable profile details and photo controls.',
    path: '/profile/edit',
    icon: Icons.manage_accounts_outlined,
  ),
  PreviewDestination(
    title: 'Quality Master',
    subtitle: 'In-memory quality records and validation workflow.',
    path: '/settings/qualities',
    icon: Icons.category_outlined,
  ),
  PreviewDestination(
    title: 'Quality Â· Empty',
    subtitle: 'Quality Master empty state and Add Quality action.',
    path: '/settings/qualities-empty',
    icon: Icons.category_outlined,
  ),
  PreviewDestination(
    title: 'Quality Â· No results',
    subtitle: 'Filtered Quality feedback and clear-search action.',
    path: '/settings/qualities-no-results',
    icon: Icons.search_off_outlined,
  ),
  PreviewDestination(
    title: 'Quality details',
    subtitle: 'Quality identity, GST rule, unit, and active status.',
    path: '/settings/qualities/1',
    icon: Icons.description_outlined,
  ),
  PreviewDestination(
    title: 'Add Quality',
    subtitle: 'Compact Quality form with v1.0 GST validation.',
    path: '/settings/qualities/new',
    icon: Icons.add_box_outlined,
  ),
  PreviewDestination(
    title: 'Edit Quality',
    subtitle: 'Populated Quality form and duplicate validation.',
    path: '/settings/qualities/1/edit',
    icon: Icons.edit_outlined,
  ),
  PreviewDestination(
    title: 'Settings / System Status',
    subtitle: 'Safe settings view; restore is intentionally unavailable.',
    path: '/settings',
    icon: Icons.settings_outlined,
  ),
  PreviewDestination(
    title: 'History · populated',
    subtitle: 'Current logical transactions across document states.',
    path: '/history',
    icon: Icons.history,
  ),
  PreviewDestination(
    title: 'History · empty',
    subtitle: 'Intentional first-use history state.',
    path: '/history-empty',
    icon: Icons.history_toggle_off_outlined,
  ),
  PreviewDestination(
    title: 'History · no results',
    subtitle: 'Filtered search state with Clear filters.',
    path: '/history-no-results',
    icon: Icons.search_off_outlined,
  ),
  PreviewDestination(
    title: 'Revision History · versions',
    subtitle: 'Challan and Bill versions with CURRENT first.',
    path: '/history/transactions/1',
    icon: Icons.manage_history_outlined,
  ),
  PreviewDestination(
    title: 'Current Challan revision',
    subtitle: 'Read-only CURRENT saved snapshot.',
    path: '/history/challans/1/revisions/2',
    icon: Icons.check_circle_outline,
  ),
  PreviewDestination(
    title: 'Old Challan revision',
    subtitle: 'Read-only historical identity, Declaration, Remark, and Taka.',
    path: '/history/challans/1/revisions/1',
    icon: Icons.history_edu_outlined,
  ),
  PreviewDestination(
    title: 'Old Bill revision',
    subtitle: 'Read-only historical Bill values and calculation snapshot.',
    path: '/history/bills/1/revisions/1',
    icon: Icons.receipt_long_outlined,
  ),
  PreviewDestination(
    title: 'Cancelled transaction history',
    subtitle: 'One consistent Cancelled linked-pair audit state.',
    path: '/history/transactions/3',
    icon: Icons.cancel_outlined,
  ),
  PreviewDestination(
    title: 'Component Gallery',
    subtitle: 'Tokens, shared primitives, interactions, and feedback states.',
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
            padding: EdgeInsets.symmetric(horizontal: SpeedySpacing.md),
            child: Center(child: Chip(label: Text('DEBUG ONLY'))),
          ),
        ],
      ),
      body: SpeedyResponsiveContainer(
        child: ListView(
          children: [
            const SpeedyPageHeader(
              title: 'Preview Home / Component Gallery',
              subtitle:
                  'All destinations use preview-only in-memory providers. No '
                  'production database, licence server, backup, restore, or '
                  'startup gate is constructed.',
            ),
            const SizedBox(height: SpeedySpacing.lg),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 360,
                mainAxisExtent: 152,
                crossAxisSpacing: SpeedySpacing.md,
                mainAxisSpacing: SpeedySpacing.md,
              ),
              itemCount: previewDestinations.length,
              itemBuilder: (context, index) {
                final item = previewDestinations[index];
                return SpeedyCard(
                  semanticLabel: item.title,
                  onTap: () => context.go(item.path),
                  child: KeyedSubtree(
                    key: Key('preview-destination-${item.path}'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(item.icon),
                        const SizedBox(height: SpeedySpacing.sm),
                        Text(
                          item.title,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: SpeedySpacing.xs),
                        Expanded(
                          child: Text(
                            item.subtitle,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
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
              height: SpeedyLayout.compactControlHeight,
              child: Row(
                children: [
                  const SizedBox(width: SpeedySpacing.xs),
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
                  const SizedBox(width: SpeedySpacing.md),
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
          constraints: const BoxConstraints(
            maxWidth: SpeedyLayout.readableContentWidth,
          ),
          child: SpeedyCard(
            padding: const EdgeInsets.all(SpeedySpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.block_outlined, size: 40),
                const SizedBox(height: SpeedySpacing.md),
                Text(title, style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: SpeedySpacing.xs),
                Text(reason, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
