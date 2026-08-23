import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/models/active_status_filter.dart';
import '../../../shared/presentation/design_system/design_system.dart';
import '../../../shared/presentation/desktop_shell.dart';
import '../application/party_list_controller.dart';
import '../domain/party.dart';

class PartyListScreen extends ConsumerStatefulWidget {
  const PartyListScreen({super.key, this.initialQuery = ''});

  final String initialQuery;

  @override
  ConsumerState<PartyListScreen> createState() => _PartyListScreenState();
}

class _PartyListScreenState extends ConsumerState<PartyListScreen> {
  late final TextEditingController _searchController;
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    final controller = ref.read(partyListControllerProvider);
    final initialQuery = widget.initialQuery.isNotEmpty
        ? widget.initialQuery
        : controller.query;
    _searchController = TextEditingController(text: initialQuery);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.initialQuery.isNotEmpty) {
        controller.setQuery(widget.initialQuery);
      } else {
        controller.load();
      }
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _search(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 250), () {
      ref.read(partyListControllerProvider).setQuery(value);
    });
  }

  Future<void> _open(String location) async {
    await context.push<Object?>(location);
    if (mounted) {
      await ref.read(partyListControllerProvider).load();
    }
  }

  Future<void> _changeActiveState(Party party) async {
    final next = !party.isActive;
    if (!next) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Deactivate party?'),
          content: Text(
            '${party.details.partyName} will remain in local history but will '
            'not appear in the active-party list.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Deactivate'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }
    await ref.read(partyListControllerProvider).setActive(party, next);
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(partyListControllerProvider);
    return DesktopShell(
      selectedIndex: 1,
      title: 'Party Master',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final gutter = SpeedyLayout.pageGutterFor(constraints.maxWidth);
          return Padding(
            padding: EdgeInsets.all(gutter),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SpeedyPageHeader(
                  title: 'Party Master',
                  subtitle:
                      'Maintain customer identity, contact, tax, and delivery '
                      'details.',
                  actions: [
                    SpeedyButton.primary(
                      key: const Key('add-party-action'),
                      label: 'Add Party',
                      icon: Icons.add,
                      onPressed: () => _open('/parties/new'),
                    ),
                  ],
                ),
                const SizedBox(height: SpeedySpacing.md),
                SurfacePanel(
                  padding: const EdgeInsets.all(SpeedySpacing.sm),
                  child: LayoutBuilder(
                    builder: (context, toolbarConstraints) => Wrap(
                      spacing: SpeedySpacing.xs,
                      runSpacing: SpeedySpacing.xs,
                      children: [
                        SizedBox(
                          key: const Key('party-search'),
                          width: toolbarConstraints.maxWidth < 720
                              ? toolbarConstraints.maxWidth
                              : 340,
                          child: SpeedySearchField(
                            controller: _searchController,
                            hintText: 'Search Party, mobile, GSTIN, or PAN',
                            semanticLabel: 'Search parties',
                            onChanged: _search,
                          ),
                        ),
                        SizedBox(
                          width: 176,
                          child: DropdownButtonFormField<ActiveStatusFilter>(
                            key: ValueKey(
                              'party-status-${controller.status.name}',
                            ),
                            initialValue: controller.status,
                            decoration: const InputDecoration(
                              labelText: 'Status',
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: ActiveStatusFilter.active,
                                child: Text('Active'),
                              ),
                              DropdownMenuItem(
                                value: ActiveStatusFilter.inactive,
                                child: Text('Inactive'),
                              ),
                              DropdownMenuItem(
                                value: ActiveStatusFilter.all,
                                child: Text('All'),
                              ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                ref
                                    .read(partyListControllerProvider)
                                    .setStatus(value);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: SpeedySpacing.md),
                Expanded(child: _content(controller)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _content(PartyListController controller) {
    if (controller.loading) {
      return const SpeedyLoadingState(message: 'Loading parties…');
    }
    if (controller.errorMessage case final message?) {
      return SpeedyErrorState(
        title: 'Parties could not be loaded',
        message: message,
        onAction: controller.load,
      );
    }
    if (controller.parties.isEmpty) {
      final filtered = controller.query.isNotEmpty;
      return SpeedyEmptyState(
        key: const Key('party-empty-state'),
        icon: filtered ? Icons.search_off_outlined : Icons.groups_outlined,
        title: filtered
            ? 'No matching parties'
            : 'No ${_statusLabel(controller.status)} parties',
        message: filtered
            ? 'Try a different name, contact, mobile number, GSTIN, or PAN.'
            : 'Add a Party to begin maintaining the Party Master.',
        actionLabel: filtered ? 'Clear search' : 'Add Party',
        onAction: filtered
            ? () {
                _searchController.clear();
                ref.read(partyListControllerProvider).setQuery('');
              }
            : () => _open('/parties/new'),
      );
    }
    return Column(
      children: [
        const _MasterListHeader(),
        Expanded(
          child: KeyedSubtree(
            key: const Key('party-list'),
            child: ListView.builder(
              key: const PageStorageKey('party-list-scroll'),
              itemCount: controller.parties.length,
              itemBuilder: (context, index) {
                final party = controller.parties[index];
                final details = party.details;
                return SpeedyMasterRecordRow(
                  key: ValueKey('party-row-${party.id}'),
                  moreMenuKey: ValueKey('party-more-${party.id}'),
                  title: details.partyName,
                  metadata:
                      [
                            details.contactPersonName,
                            details.mobileNumber,
                            details.billingCity,
                            details.gstin == null
                                ? null
                                : 'GSTIN ${details.gstin}',
                          ]
                          .whereType<String>()
                          .where((value) => value.isNotEmpty)
                          .toList(),
                  wideColumns: [
                    SpeedyMasterRecordColumn(
                      value: details.mobileNumber,
                      width: 116,
                    ),
                    SpeedyMasterRecordColumn(
                      value: details.billingCity,
                      width: 116,
                    ),
                    SpeedyMasterRecordColumn(value: details.gstin, width: 154),
                  ],
                  isActive: party.isActive,
                  onView: () => _open('/parties/${party.id}'),
                  onEdit: () => _open('/parties/${party.id}/edit'),
                  onToggleActive: () => _changeActiveState(party),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  String _statusLabel(ActiveStatusFilter status) => switch (status) {
    ActiveStatusFilter.active => 'active',
    ActiveStatusFilter.inactive => 'inactive',
    ActiveStatusFilter.all => 'saved',
  };
}

class _MasterListHeader extends StatelessWidget {
  const _MasterListHeader();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: SpeedySpacing.md),
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      child: Row(
        children: [
          Expanded(
            child: Text('PARTY', style: Theme.of(context).textTheme.labelSmall),
          ),
          if (constraints.maxWidth >= 820) ...[
            const _HeaderCell(label: 'MOBILE', width: 116),
            const _HeaderCell(label: 'CITY', width: 116),
            const _HeaderCell(label: 'GSTIN', width: 154),
          ],
          const SizedBox(width: SpeedySpacing.md),
          Text(
            'STATUS / ACTIONS',
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
    ),
  );
}

class _HeaderCell extends StatelessWidget {
  const _HeaderCell({required this.label, required this.width});

  final String label;
  final double width;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: SpeedySpacing.md),
    child: SizedBox(
      width: width,
      child: Text(label, style: Theme.of(context).textTheme.labelSmall),
    ),
  );
}
